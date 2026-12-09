package com.lekas.lekas;

import android.app.Activity;
import android.app.KeyguardManager;
import android.content.Intent;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/**
 * Device credential check through the system confirmation screen
 * (KeyguardManager.createConfirmDeviceCredentialIntent): the enrolled
 * biometric, PIN, pattern or password, drawn by Android itself.
 *
 * This deliberately avoids androidx.biometric, which needs a
 * FragmentActivity: the app runs on a plain FlutterActivity. The result is
 * only a yes or no, never a secret.
 */
public final class LekasBiometricChannel implements MethodChannel.MethodCallHandler {
    public static final String NAME = "lekas/biometric";
    private static final int REQUEST_CONFIRM = 6201;

    private static LekasBiometricChannel instance;

    private final Activity activity;
    private MethodChannel.Result pending;

    private LekasBiometricChannel(Activity activity) {
        this.activity = activity;
    }

    public static void register(Activity activity, BinaryMessenger messenger) {
        MethodChannel channel = new MethodChannel(messenger, NAME);
        LekasBiometricChannel handler = new LekasBiometricChannel(activity);
        channel.setMethodCallHandler(handler);
        instance = handler;
    }

    /** Returns true when this result belonged to the credential prompt. */
    public static boolean onActivityResult(int requestCode, int resultCode, Intent data) {
        LekasBiometricChannel handler = instance;
        if (requestCode != REQUEST_CONFIRM || handler == null) return false;
        handler.finish(resultCode == Activity.RESULT_OK);
        return true;
    }

    /** Answers a pending prompt when the activity goes away. */
    public static void onActivityDestroyed() {
        LekasBiometricChannel handler = instance;
        if (handler != null) handler.finish(false);
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        switch (call.method) {
            case "available":
                result.success(isDeviceSecure());
                break;
            case "authenticate":
                if (pending != null) {
                    result.error("busy", "A confirmation is already open.", null);
                    return;
                }
                if (!isDeviceSecure()) {
                    result.success(false);
                    return;
                }
                KeyguardManager manager =
                        (KeyguardManager) activity.getSystemService(Activity.KEYGUARD_SERVICE);
                Intent intent = manager.createConfirmDeviceCredentialIntent(
                        call.argument("title"), call.argument("subtitle"));
                if (intent == null) {
                    result.success(false);
                    return;
                }
                pending = result;
                activity.startActivityForResult(intent, REQUEST_CONFIRM);
                break;
            default:
                result.notImplemented();
        }
    }

    private boolean isDeviceSecure() {
        KeyguardManager manager =
                (KeyguardManager) activity.getSystemService(Activity.KEYGUARD_SERVICE);
        return manager != null && manager.isDeviceSecure();
    }

    private void finish(boolean unlocked) {
        MethodChannel.Result result = pending;
        pending = null;
        if (result != null) result.success(unlocked);
    }
}
