package ltd.whitehorn.company;

import java.math.BigDecimal;

/**
 * JSON request/response shapes for the Company System API.
 *
 * <p>These records are the <em>only</em> place data is reshaped — from the RPG
 * field names the compiled programs expose (XID, XNAME, ...) into a clean HTTP
 * contract. No business logic lives here; the values come straight out of the
 * RPG modules.
 */
public final class Dto {
    private Dto() {}

    /** A department list row (from the DEPTS subfile: XID, XNAME). */
    public record Department(String id, String name) {}

    /** Department detail (from the empdet nomain export getDeptDetail). */
    public record DepartmentDetail(String id, String name, String location,
                                   BigDecimal totalSalaries) {}

    /** An employee list row (from the EMPLOYEES subfile: XID, XNAME, XJOB). */
    public record Employee(String id, String name, String job) {}

    /** Employee detail (from the empdet nomain export getEmployeeDetail). */
    public record EmployeeDetail(String id, String name, BigDecimal netIncome) {}

    /**
     * Create-employee request body. salary and phone are strings because the
     * underlying RPG screen fields (XSAL, XTEL) are alphanumeric and the RPG
     * itself validates them as numeric — we forward the operator's raw input.
     */
    public record NewEmployee(String firstName, String middleInit, String lastName,
                              String job, String salary, String phone) {}

    /** Outcome of driving the NEWEMP data-entry program. */
    public record CreateResult(boolean accepted, String message, String id) {}

    /** Generic error envelope. */
    public record ApiError(String error) {}
}
