package ltd.whitehorn.company;

import io.javalin.Javalin;

import ltd.whitehorn.rpg.host.RpgHostException;
import ltd.whitehorn.rpg.types.RpgException;

/**
 * REST front door for the IBM i Company System.
 *
 * <p>Every route delegates to {@link CompanyService}, which calls the compiled
 * (but otherwise untouched) RPG. This class only does HTTP: routing, JSON, and
 * mapping RPG/DB failures to status codes.
 *
 * <p>Configuration (environment variables):
 * <pre>
 *   JDBC_URL       jdbc:as400://HOST;libraries=CMPSYS   (the Db2 for i with the app schema)
 *   JDBC_USER      user profile
 *   JDBC_PASSWORD  password
 *   PORT           listen port (default 7000)
 * </pre>
 */
public final class App {

    public static void main(String[] args) {
        // Belt-and-suspenders: the jt400 driver must never try to open a Swing
        // sign-on dialog on a server thread (paired with prompt=false on the
        // connection). A bad credential should surface as an exception, not a UI.
        System.setProperty("com.ibm.as400.access.AS400.guiAvailable", "false");

        String url  = env("JDBC_URL", null);
        String user = env("JDBC_USER", "");
        String pass = env("JDBC_PASSWORD", "");
        int port    = Integer.parseInt(env("PORT", "7000"));

        if (url == null) {
            System.err.println("[warn] JDBC_URL is not set — the server will start and "
                    + "/health will respond, but data endpoints will return 503 until a "
                    + "Db2 for i connection is configured.");
        }

        CompanyService svc = new CompanyService(new SimpleDataSource(url, user, pass));
        Javalin app = Javalin.create(cfg -> cfg.showJavalinBanner = false);

        // --- health / index -------------------------------------------------
        app.get("/health", ctx -> ctx.result("ok"));

        // --- departments ----------------------------------------------------
        app.get("/departments", ctx -> ctx.json(svc.listDepartments()));

        app.get("/departments/{no}", ctx -> {
            var d = svc.getDepartment(ctx.pathParam("no"));
            if (d.isEmpty()) { ctx.status(404).json(new Dto.ApiError("department not found")); return; }
            ctx.json(d.get());
        });

        app.get("/departments/{no}/employees",
                ctx -> ctx.json(svc.listEmployees(ctx.pathParam("no"))));

        app.post("/departments/{no}/employees", ctx -> {
            var body = ctx.bodyAsClass(Dto.NewEmployee.class);
            var r = svc.createEmployee(ctx.pathParam("no"), body);
            ctx.status(r.accepted() ? 201 : 422).json(r);
        });

        // --- employees ------------------------------------------------------
        app.get("/employees/{no}", ctx -> {
            var e = svc.getEmployee(ctx.pathParam("no"));
            if (e.isEmpty()) { ctx.status(404).json(new Dto.ApiError("employee not found")); return; }
            ctx.json(e.get());
        });

        // --- failure mapping ------------------------------------------------
        // An unhandled RPG-level failure (halt, file/status error, decimal overflow).
        app.exception(RpgException.class, (e, ctx) ->
                ctx.status(502).json(new Dto.ApiError("RPG error: " + e.getMessage())));
        // Could not drive the screen program to a clean result.
        app.exception(RpgHostException.class, (e, ctx) ->
                ctx.status(502).json(new Dto.ApiError("RPG host error: " + e.getMessage())));
        // Database / connectivity.
        app.exception(java.sql.SQLException.class, (e, ctx) ->
                ctx.status(503).json(new Dto.ApiError("database unavailable: " + e.getMessage())));
        app.exception(IllegalArgumentException.class, (e, ctx) ->
                ctx.status(400).json(new Dto.ApiError(e.getMessage())));

        app.start(port);
        System.out.println("Company System API listening on http://localhost:" + port);
    }

    private static String env(String name, String dflt) {
        String v = System.getenv(name);
        return (v == null || v.isBlank()) ? dflt : v;
    }

    private App() {}
}
