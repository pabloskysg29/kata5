
package kata5;

import com.google.gson.Gson;
import io.javalin.Javalin;
import io.javalin.config.JavalinConfig;
import io.javalin.http.Context;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.Map;

public final class Webservice {

	private final String id;
	private final String host;
	private final String serviceName;
	private final int port;
	private final String consul;
	private final Gson gson = new Gson();

	public Webservice(String id, String host, String serviceName,
					  int port, String consul) {
		this.id = id;
		this.host = host;
		this.serviceName = serviceName;
		this.port = port;
		this.consul = consul;
	}

	public void start() throws IOException, InterruptedException {
		Javalin app = Javalin.create(this::init).start(host, port);

		try {
			register();
			System.out.println("Registered: " + id + " as " + serviceName);
		} catch (IOException | InterruptedException | RuntimeException e) {
			app.stop();
			throw e;
		}
	}

	private void init(JavalinConfig config) {
		config.routes.get("/", this::fibonacci);
		config.routes.get("/health", this::health);
	}

	private void health(Context context) {
		context.result("OK");
	}

	private void fibonacci(Context context) {
		try {
			int n = Integer.parseInt(context.queryParam("n"));

			if (n < 0 || n > 50) {
				throw new NumberFormatException();
			}

			context.header("X-Node", id);
			context.contentType("application/json");
			context.result(gson.toJson(sequence(n)));

		} catch (NumberFormatException e) {
			context.status(400).result("n debe estar entre 0 y 50");
		}
	}

	private long[] sequence(int n) {
		long[] result = new long[n];

		long a = 0;
		long b = 1;

		for (int i = 0; i < n; i++) {
			result[i] = a;
			long next = a + b;
			a = b;
			b = next;
		}

		return result;
	}

	private void register() throws IOException, InterruptedException {
		try (HttpClient client = HttpClient.newBuilder()
				.connectTimeout(Duration.ofSeconds(3))
				.build()) {

			HttpResponse<String> response = client.send(
					registrationRequest(),
					HttpResponse.BodyHandlers.ofString()
			);

			if (response.statusCode() / 100 != 2) {
				throw new IOException(
						"Error de registro: " + response.statusCode()
				);
			}
		}
	}

	private HttpRequest registrationRequest() {
		return HttpRequest.newBuilder(
						URI.create(consul)
								.resolve("/v1/agent/service/register"))
				.timeout(Duration.ofSeconds(5))
				.header("Content-Type", "application/json")
				.PUT(HttpRequest.BodyPublishers.ofString(json()))
				.build();
	}

	private String advertisedHost() {
		if (host.equals("localhost")
				|| host.equals("127.0.0.1")
				|| host.equals("0.0.0.0")) {
			return "host.docker.internal";
		}

		return host;
	}

	private String healthUrl() {
		return "http://" + advertisedHost() + ":" + port + "/health";
	}

	private String json() {
		return gson.toJson(Map.of(
				"ID", id,
				"Name", serviceName,
				"Address", advertisedHost(),
				"Port", port,
				"Check", Map.of(
						"HTTP", healthUrl(),
						"Interval", "5s",
						"Timeout", "2s",
						"DeregisterCriticalServiceAfter", "10m"
				)
		));
	}
}