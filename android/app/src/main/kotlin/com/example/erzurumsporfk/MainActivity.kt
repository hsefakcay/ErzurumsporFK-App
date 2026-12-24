package com.example.erzurumsporfk

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android 12+ açılış logosunu soldurarak kapatıyor. Altındaki ilk Flutter karesi
            // aynı logoyu gösterdiği için hemen kaldırılır; logo geçişte kararmaz.
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
        super.onCreate(savedInstanceState)
    }
}
