package com.gomelnews.gomel_news;

import io.flutter.app.FlutterApplication;
import io.flutter.plugin.common.PluginRegistry;
import io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingPlugin;

public class Application extends FlutterApplication implements PluginRegistry.RegistrarActivityListener {
    @Override
    public void onCreate() {
        super.onCreate();
    }

    @Override
    public void onActivityResult(int requestCode, int resultCode, android.content.Intent data) {
        // Handle activity result
    }
}
