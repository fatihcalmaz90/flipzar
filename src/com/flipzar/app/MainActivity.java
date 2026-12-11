package com.flipzar.app;

import android.app.Activity;
import android.content.Context;
import android.graphics.Color;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.Build;
import android.os.Bundle;
import android.media.AudioAttributes;
import android.os.VibrationAttributes;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.util.Log;
import android.view.WindowManager;
import android.webkit.ConsoleMessage;
import android.webkit.WebChromeClient;
import android.webkit.JavascriptInterface;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

public class MainActivity extends Activity implements SensorEventListener {

    private WebView web;
    private SensorManager sensors;
    private Sensor accel;
    private long lastShake = 0;

    private static final float SHAKE_G = 2.3f;     // force needed, in g
    private static final long SHAKE_GAP_MS = 1200; // min time between shakes

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);

        web = new WebView(this);
        web.setBackgroundColor(Color.TRANSPARENT);
        web.setOverScrollMode(WebView.OVER_SCROLL_NEVER);
        web.setVerticalScrollBarEnabled(false);
        web.setHorizontalScrollBarEnabled(false);
        web.setHapticFeedbackEnabled(false);

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setTextZoom(100);

        web.setWebViewClient(new WebViewClient());
        web.setWebChromeClient(new WebChromeClient() {
            @Override
            public boolean onConsoleMessage(ConsoleMessage m) {
                Log.i("Flipzar", m.message());
                return true;
            }
        });
        web.addJavascriptInterface(new Bridge(this), "FlipzarNative");
        web.loadUrl("file:///android_asset/index.html");
        setContentView(web);

        sensors = (SensorManager) getSystemService(Context.SENSOR_SERVICE);
        if (sensors != null) accel = sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER);
    }

    @Override
    protected void onResume() {
        super.onResume();
        web.onResume();
        if (accel != null) sensors.registerListener(this, accel, SensorManager.SENSOR_DELAY_GAME);
    }

    @Override
    protected void onPause() {
        if (accel != null) sensors.unregisterListener(this);
        web.onPause();
        super.onPause();
    }

    @Override
    public void onSensorChanged(SensorEvent e) {
        float gx = e.values[0] / SensorManager.GRAVITY_EARTH;
        float gy = e.values[1] / SensorManager.GRAVITY_EARTH;
        float gz = e.values[2] / SensorManager.GRAVITY_EARTH;
        double g = Math.sqrt(gx * gx + gy * gy + gz * gz);
        long now = System.currentTimeMillis();
        if (g > SHAKE_G && now - lastShake > SHAKE_GAP_MS) {
            lastShake = now;
            web.evaluateJavascript("window.flipzarShake && window.flipzarShake()", null);
        }
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) { }

    @Override
    @SuppressWarnings("deprecation")
    public void onBackPressed() {
        web.evaluateJavascript("window.flipzarBack ? window.flipzarBack() : false", value -> {
            if (!"true".equals(value)) MainActivity.super.onBackPressed();
        });
    }

    @SuppressWarnings("deprecation")
    private Vibrator vibrator() {
        if (Build.VERSION.SDK_INT >= 31) {
            VibratorManager vm = (VibratorManager) getSystemService(Context.VIBRATOR_MANAGER_SERVICE);
            if (vm != null) return vm.getDefaultVibrator();
        }
        return (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
    }

    // Short "tap" when the roll starts, a stronger pulse when the result lands.
    // Sent as media vibration so HyperOS/MIUI touch-haptic settings don't swallow it.
    @SuppressWarnings("deprecation")
    private void buzz(int ms) {
        Vibrator v = vibrator();
        if (v == null || !v.hasVibrator()) return;
        boolean tap = ms <= 20;
        int amp = v.hasAmplitudeControl() ? 255 : VibrationEffect.DEFAULT_AMPLITUDE;
        VibrationEffect effect;
        if (tap && Build.VERSION.SDK_INT >= 29) effect = VibrationEffect.createPredefined(VibrationEffect.EFFECT_HEAVY_CLICK);
        else effect = VibrationEffect.createOneShot(tap ? 35 : 80, amp);
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                v.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_MEDIA));
            } else {
                v.vibrate(effect, new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build());
            }
        } catch (RuntimeException e) {
            v.vibrate(VibrationEffect.createOneShot(tap ? 35 : 80, VibrationEffect.DEFAULT_AMPLITUDE));
        }
    }

    public static class Bridge {
        private final MainActivity app;
        Bridge(MainActivity app) { this.app = app; }

        @JavascriptInterface
        public void vibrate(int ms) {
            app.buzz(ms);
        }
    }
}
