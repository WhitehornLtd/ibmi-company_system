package ltd.whitehorn.company;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import javax.sql.DataSource;

import ltd.whitehorn.rpg.host.FormSubmit;
import ltd.whitehorn.rpg.host.ListCapture;
import ltd.whitehorn.rpg.host.RpgHost;
import ltd.whitehorn.rpg.host.RpgRecord;
import ltd.whitehorn.rpg.host.SubmitResult;
import ltd.whitehorn.rpg.runtime.RpgActivationGroup;
import ltd.whitehorn.rpg.types.PackedDecimal;
import ltd.whitehorn.rpg.types.RpgString;

import ltd.whitehorn.company.rpg.DEPTS;
import ltd.whitehorn.company.rpg.EMPDET;
import ltd.whitehorn.company.rpg.EMPLOYEES;
import ltd.whitehorn.company.rpg.NEWEMP;

/**
 * The adapter layer: every method here is a thin call into the <em>unmodified</em>
 * compiled RPG. Nothing reimplements the app's logic — reads run through the RPG's
 * own programs and its {@code empdet} service module, and the create runs through
 * NEWEMP's data-entry flow.
 *
 * <p>Two integration patterns, both from the Triton host API:
 * <ul>
 *   <li><b>Screen-fused logic</b> (department/employee lists, employee create) is
 *       reached by running the display-file program headless with an {@link RpgHost}
 *       capture — {@link ListCapture} to read a subfile, {@link FormSubmit} to drive
 *       a data-entry screen.</li>
 *   <li><b>The {@code empdet} nomain module</b> exposes {@code getDeptDetail} /
 *       {@code getEmployeeDetail} as plain methods, called directly.</li>
 * </ul>
 */
public final class CompanyService {

    private final DataSource ds;
    private final RpgHost host;

    public CompanyService(DataSource ds) {
        this.ds = ds;
        // One shared, thread-safe host. Each run binds a fresh activation group
        // and borrows a connection from the DataSource, so runs are independent.
        this.host = RpgHost.builder()
                .dataSource(ds)
                .timeout(Duration.ofSeconds(30))
                .build();
    }

    // ---- Departments -------------------------------------------------------

    /** List departments by running DEPTS headless and reading its subfile. */
    public List<Dto.Department> listDepartments() {
        ListCapture cap = new ListCapture();          // DEPTS exits on F3 (the default)
        host.run(new DEPTS(), cap);
        List<Dto.Department> out = new ArrayList<>();
        for (RpgRecord r : cap.rows()) {
            out.add(new Dto.Department(r.getString("XID").trim(), r.getString("XNAME").trim()));
        }
        return out;
    }

    /** Department detail via the empdet nomain export. Empty if not found. */
    public Optional<Dto.DepartmentDetail> getDepartment(String deptNo) throws SQLException {
        return withEmpdet(e -> {
            e.getDeptDetail(new RpgString(deptNo, 3));
            if (!e.__ret_GETDEPTDETAIL$found) return Optional.empty();
            return Optional.of(new Dto.DepartmentDetail(
                    deptNo.trim(),
                    e.__ret_GETDEPTDETAIL$deptname,
                    e.__ret_GETDEPTDETAIL$location,
                    decimal(e.__ret_GETDEPTDETAIL$totalsalaries)));
        });
    }

    // ---- Employees ---------------------------------------------------------

    /**
     * List the employees in a department by running EMPLOYEES(deptNo) headless.
     * A non-existent department yields an empty list (EMPLOYEES returns without
     * painting its subfile in that case).
     */
    public List<Dto.Employee> listEmployees(String deptNo) {
        EMPLOYEES prog = new EMPLOYEES();
        prog._param_DEPTNO = new RpgString(deptNo, 3);   // *ENTRY parm, read at run() start
        ListCapture cap = new ListCapture().exitKey(12); // EMPLOYEES exits on F12
        host.run(prog, cap);
        List<Dto.Employee> out = new ArrayList<>();
        for (RpgRecord r : cap.rows()) {
            out.add(new Dto.Employee(
                    r.getString("XID").trim(),
                    r.getString("XNAME").trim(),
                    r.getString("XJOB").trim()));
        }
        return out;
    }

    /** Employee detail via the empdet nomain export. Empty if not found. */
    public Optional<Dto.EmployeeDetail> getEmployee(String empNo) throws SQLException {
        return withEmpdet(e -> {
            e.getEmployeeDetail(new RpgString(empNo, 6));
            if (!e.__ret_GETEMPLOYEEDETAIL$found) return Optional.empty();
            return Optional.of(new Dto.EmployeeDetail(
                    empNo.trim(),
                    e.__ret_GETEMPLOYEEDETAIL$name,
                    decimal(e.__ret_GETEMPLOYEEDETAIL$netincome)));
        });
    }

    /**
     * Create an employee by driving NEWEMP's data-entry screen. The RPG performs
     * its own validation and INSERT; we only seed the input fields and read back
     * the result. XID (auto-generated) and XDEPT (from the parm) are output-only.
     */
    public Dto.CreateResult createEmployee(String deptNo, Dto.NewEmployee body) {
        NEWEMP prog = new NEWEMP();
        prog._param_CURRENTDEPARTMENT = new RpgString(deptNo, 3);

        FormSubmit form = FormSubmit.into("DETAIL")
                .set("XFIRST", body.firstName())
                .set("XINIT",  body.middleInit())
                .set("XLAST",  body.lastName())
                .set("XJOB",   body.job())
                .set("XSAL",   body.salary())    // alpha field — seed as String
                .set("XTEL",   body.phone())     // alpha field — seed as String
                .submitOn(FormSubmit.ENTER)
                .messageField("XERR")
                .successWhen(f -> f.getString("XERR").isBlank());
        host.run(prog, form);

        SubmitResult sr = form.submitResult();
        String id = null;
        if (sr.fields() != null && sr.fields().has("XID")) {
            id = sr.fields().getString("XID").trim();
        }
        String message = sr.message() == null ? null : sr.message().trim();
        return new Dto.CreateResult(sr.accepted(), message, id);
    }

    // ---- helpers -----------------------------------------------------------

    /** Functional type that may throw, so try-with-resources works in a lambda. */
    @FunctionalInterface
    private interface EmpdetFn<T> { T apply(EMPDET e) throws SQLException; }

    /**
     * Run a block against a freshly-constructed empdet module wired to its own
     * borrowed connection. empdet is nomain, so it is not driven by RpgHost — we
     * manage its lifecycle: activation group first (holds the connection), then
     * {@code _initSql}, then the export call.
     */
    private <T> T withEmpdet(EmpdetFn<T> fn) throws SQLException {
        try (Connection c = ds.getConnection()) {
            EMPDET e = new EMPDET();
            e.setActivationGroup(new RpgActivationGroup());
            e._initSql(c);
            return fn.apply(e);
        }
    }

    /** SQL NULL into a packed field can arrive as a null holder — treat as zero. */
    private static BigDecimal decimal(PackedDecimal p) {
        return p == null ? BigDecimal.ZERO : p.toBigDecimal();
    }
}
