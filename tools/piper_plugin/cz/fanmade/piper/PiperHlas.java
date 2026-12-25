package cz.fanmade.piper;

import android.content.res.AssetManager;
import android.util.Log;
import com.k2fsa.sherpa.onnx.GeneratedAudio;
import com.k2fsa.sherpa.onnx.OfflineTts;
import com.k2fsa.sherpa.onnx.OfflineTtsConfig;
import com.k2fsa.sherpa.onnx.OfflineTtsVitsModelConfig;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

/** Cesky hlas Piper (cs_CZ-jirka) primo v telefonu, bez internetu. Hotova rec se ulozi jako 16bit PCM 22050 Hz. */
public class PiperHlas extends GodotPlugin {
    private static final String[] DATA = {"cs_dict", "phondata", "phonindex", "phontab", "intonations", "lang/zlw/cs"};
    private final ExecutorService fronta = Executors.newSingleThreadExecutor();
    private volatile String chyba = "";
    private OfflineTts tts = null;

    public PiperHlas(Godot godot) { super(godot); }

    @Override public String getPluginName() { return "PiperHlas"; }

    /** "" = v poradku, jinak popis posledni chyby */
    @UsedByGodot public String chyba() { return chyba; }

    /** Na pozadi namluvi text a vysledek ulozi do souboru cesta (objevi se az hotovy). */
    @UsedByGodot public void rekni(final String text, final String cesta) {
        fronta.execute(() -> {
            try {
                File cil = new File(cesta);
                if (cil.exists()) return;
                if (tts == null) nacti();
                GeneratedAudio a = tts.generate(text, 0, 1.0f);
                byte[] b = uprav(a.getSamples(), a.getSampleRate());
                if (b.length == 0) throw new Exception("prazdny zvuk");
                cil.getParentFile().mkdirs();
                File t = new File(cesta + ".cast");
                try (OutputStream o = new FileOutputStream(t)) { o.write(b); }
                if (!t.renameTo(cil)) throw new Exception("nelze ulozit " + cesta);
                chyba = "";
                Log.i("PiperHlas", "hotovo, bajtu: " + b.length);
            } catch (Throwable e) {
                chyba = String.valueOf(e);
                Log.e("PiperHlas", "chyba", e);
            }
        });
    }

    private void nacti() throws Exception {
        AssetManager am = getActivity().getAssets();
        File kam = new File(getActivity().getFilesDir(), "piper_data");
        for (String s : DATA) {
            File f = new File(kam, s);
            if (f.length() > 0) continue;
            f.getParentFile().mkdirs();
            File t = new File(f.getPath() + ".cast");
            try (InputStream i = am.open("piper/espeak-ng-data/" + s); OutputStream o = new FileOutputStream(t)) {
                byte[] b = new byte[65536];
                int n;
                while ((n = i.read(b)) > 0) o.write(b, 0, n);
            }
            if (!t.renameTo(f)) throw new Exception("nelze ulozit " + s);
        }
        OfflineTtsConfig c = new OfflineTtsConfig();
        OfflineTtsVitsModelConfig v = c.getModel().getVits();
        v.setModel("piper/jirka.onnx");
        v.setTokens("piper/tokens.txt");
        v.setDataDir(kam.getPath());
        v.setLengthScale(1.12f);
        c.getModel().setNumThreads(2);
        tts = new OfflineTts(am, c);
    }

    /** Stejna uprava jako u zabudovanych hlaseni: horni propust 180 Hz, dolni 6500 Hz, vyrovnana hlasitost. */
    static byte[] uprav(float[] x, int sr) {
        for (int k = 0; k < 2; k++) {
            filtr(x, 180.0 / sr, 0.70711, true);
            filtr(x, 6500.0 / sr, 1.0, false);
            double g = Math.tan(Math.PI * 6500.0 / sr), a = g / (1 + g), z = 0;   // 1. rad
            for (int i = 0; i < x.length; i++) {
                double w = (x[i] - z) * a, y = w + z;
                z = y + w;
                x[i] = (float) y;
            }
        }
        float m = 1e-6f;
        for (float s : x) m = Math.max(m, Math.abs(s));
        byte[] b = new byte[x.length * 2];
        for (int i = 0; i < x.length; i++) {
            int s = Math.round(x[i] / m * 28800f);
            b[2 * i] = (byte) s;
            b[2 * i + 1] = (byte) (s >> 8);
        }
        return b;
    }

    private static void filtr(float[] x, double f, double q, boolean horni) {
        double w = 2 * Math.PI * f, c = Math.cos(w), al = Math.sin(w) / (2 * q), a0 = 1 + al;
        double b1 = (horni ? -(1 + c) : 1 - c) / a0, b0 = (horni ? -b1 : b1) / 2, a1 = -2 * c / a0, a2 = (1 - al) / a0;
        double x1 = 0, x2 = 0, y1 = 0, y2 = 0;
        for (int i = 0; i < x.length; i++) {
            double y = b0 * (x[i] + x2) + b1 * x1 - a1 * y1 - a2 * y2;
            x2 = x1; x1 = x[i]; y2 = y1; y1 = y;
            x[i] = (float) y;
        }
    }
}
