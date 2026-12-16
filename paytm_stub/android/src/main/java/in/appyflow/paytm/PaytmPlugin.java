package in.appyflow.paytm;

import androidx.annotation.NonNull;

import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;

// Stub: real Paytm native SDK (com.paytm.appinvokesdk:appinvokesdk:1.6.4) is
// served only from artifactory.paytm.in, which returns 503 outside Paytm's
// network, breaking CI. This stub keeps the MethodChannel contract so the
// Dart screen compiles/runs; it always reports an error instead of charging.
public class PaytmPlugin implements FlutterPlugin, MethodCallHandler {
    private MethodChannel channel;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding flutterPluginBinding) {
        channel = new MethodChannel(flutterPluginBinding.getBinaryMessenger(), "paytm");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
        if (call.method.equals("payWithPaytm")) {
            Map<String, Object> out = new HashMap<>();
            out.put("error", true);
            out.put("errorMessage", "Paytm native SDK unavailable in this build (CI stub)");
            result.success(out);
        } else {
            result.notImplemented();
        }
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        if (channel != null) {
            channel.setMethodCallHandler(null);
        }
    }
}
