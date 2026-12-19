package kata5;

public class Main {

	static void main(String[] args) throws Exception {

		if (args.length != 5) {
			System.out.println("Uso: id host servicio puerto consul");
			return;
		}

		Webservice webservice = new Webservice(
				args[0],
				args[1],
				args[2],
				Integer.parseInt(args[3]),
				args[4]
		);
		webservice.start();
	}
}
