// Pengunduh HTTPS kecil dengan pemeriksaan sertifikat bawaan Android.
// Pakai: CLASSPATH=dl.dex app_process /system/bin Dl <url> <file>
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

public class Dl {
    public static void main(String[] a) {
        try {
            byte[] body = null;
            if (a[0].equals("post")) { // post <url> <file-isi> <file-hasil>
                java.io.FileInputStream f = new java.io.FileInputStream(a[2]);
                byte[] t = new byte[8192];
                int len = f.read(t);
                f.close();
                body = java.util.Arrays.copyOf(t, len);
                a = new String[] {a[1], a[3]};
            }
            boolean plain = a[0].equals("plain"); // hanya untuk daftar publik
            if (plain) a = new String[] {a[1], a[2]};
            URL u = new URL(a[0]);
            for (int hop = 0; hop < 6; hop++) {
                if (!plain && !u.getProtocol().equals("https")) throw new Exception("bukan https");
                HttpURLConnection c = (HttpURLConnection) u.openConnection();
                c.setInstanceFollowRedirects(false);
                c.setConnectTimeout(20000);
                c.setReadTimeout(60000);
                c.setRequestProperty("User-Agent", "dns-vpn-module");
                if (body != null) {
                    c.setRequestMethod("POST");
                    c.setDoOutput(true);
                    c.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
                    c.setRequestProperty("CF-Client-Version", "a-6.38.9-5641");
                    c.getOutputStream().write(body);
                }
                int code = c.getResponseCode();
                if (body == null && code >= 300 && code < 400) { u = new URL(u, c.getHeaderField("Location")); continue; }
                if (code != 200) throw new Exception("HTTP " + code);
                long want = c.getContentLength(), got = 0;
                InputStream in = c.getInputStream();
                OutputStream out = new FileOutputStream(a[1]);
                byte[] b = new byte[65536];
                for (int n; (n = in.read(b)) > 0; got += n) out.write(b, 0, n);
                out.close();
                in.close();
                if (want >= 0 && got != want) throw new Exception("unduhan terpotong");
                System.exit(0);
            }
            throw new Exception("terlalu banyak redirect");
        } catch (Exception e) {
            System.err.println("unduh gagal: " + e.getMessage());
            System.exit(1);
        }
    }
}
