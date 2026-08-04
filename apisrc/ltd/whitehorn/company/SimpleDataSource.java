package ltd.whitehorn.company;

import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.SQLFeatureNotSupportedException;
import java.util.Properties;
import java.util.logging.Logger;
import javax.sql.DataSource;

/**
 * Minimal {@link DataSource} over a JDBC URL — one physical connection per
 * {@code getConnection()}, no pooling.
 *
 * <p>The jt400 (IBM Toolbox) driver auto-registers via the JDBC 4 service
 * loader, so any {@code jdbc:as400://host;libraries=CMPSYS} URL works with no
 * driver-specific code here. RpgHost borrows a connection from this per run;
 * the empdet nomain calls borrow one per request. For heavier use, swap this
 * for a pool (jt400's AS400JDBCConnectionPoolDataSource, HikariCP, ...) — the
 * rest of the app is unaffected.
 */
public final class SimpleDataSource implements DataSource {
    private final String url, user, password;

    public SimpleDataSource(String url, String user, String password) {
        this.url = url;
        this.user = user;
        this.password = password;
    }

    @Override public Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, props(user, password));
    }

    @Override public Connection getConnection(String u, String p) throws SQLException {
        return DriverManager.getConnection(url, props(u, p));
    }

    /**
     * Connection properties. Crucially, {@code prompt=false} tells the jt400
     * driver never to open an interactive sign-on dialog — a bad or incomplete
     * credential must fail fast with an exception, not block a request thread.
     */
    private static Properties props(String u, String p) {
        Properties pr = new Properties();
        if (u != null) pr.put("user", u);
        if (p != null) pr.put("password", p);
        pr.put("prompt", "false");
        return pr;
    }

    @Override public PrintWriter getLogWriter() { return null; }
    @Override public void setLogWriter(PrintWriter out) {}
    @Override public void setLoginTimeout(int seconds) {}
    @Override public int getLoginTimeout() { return 0; }
    @Override public Logger getParentLogger() throws SQLFeatureNotSupportedException {
        throw new SQLFeatureNotSupportedException();
    }
    @Override public <T> T unwrap(Class<T> iface) throws SQLException {
        if (iface.isInstance(this)) return iface.cast(this);
        throw new SQLException("not a wrapper for " + iface);
    }
    @Override public boolean isWrapperFor(Class<?> iface) { return iface.isInstance(this); }
}
