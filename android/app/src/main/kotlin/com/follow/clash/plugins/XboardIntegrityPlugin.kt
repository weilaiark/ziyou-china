package com.follow.clash.plugins

import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

/** 第 4 轮 A：签名证书 / 风险信号 / 网络类型。只读，不拦截任何东西。 */
class XboardIntegrityPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "xboard/integrity")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "certSha256" -> result.success(certSha256())
                "riskSignals" -> result.success(riskSignals())
                "networkType" -> result.success(networkType())
                else -> result.notImplemented()
            }
        } catch (e: Throwable) {
            result.error("xboard", e.javaClass.simpleName, null)
        }
    }

    private fun sha256Hex(bytes: ByteArray): String =
        MessageDigest.getInstance("SHA-256").digest(bytes)
            .joinToString("") { "%02x".format(it) }

    @Suppress("DEPRECATION")
    private fun certSha256(): List<String> {
        val pm = context.packageManager
        val name = context.packageName
        val sigs = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val info = pm.getPackageInfo(name, PackageManager.GET_SIGNING_CERTIFICATES).signingInfo
                ?: return emptyList()
            if (info.hasMultipleSigners()) info.apkContentsSigners
            else info.signingCertificateHistory
        } else {
            pm.getPackageInfo(name, PackageManager.GET_SIGNATURES).signatures
        }
        return sigs?.map { sha256Hex(it.toByteArray()) } ?: emptyList()
    }

    private fun riskSignals(): Map<String, Boolean> {
        val root = listOf(
            "/system/bin/su", "/system/xbin/su", "/sbin/su",
            "/system/app/Superuser.apk", "/data/adb/magisk",
        ).any { File(it).exists() } || (Build.TAGS?.contains("test-keys") == true)
        val emulator = Build.FINGERPRINT.startsWith("generic") ||
            Build.FINGERPRINT.contains("emulator") ||
            Build.MODEL.contains("Emulator") ||
            Build.MODEL.contains("Android SDK built for") ||
            Build.HARDWARE.contains("goldfish") ||
            Build.HARDWARE.contains("ranchu")
        val hook = try {
            Class.forName("de.robv.android.xposed.XposedBridge"); true
        } catch (_: Throwable) {
            try {
                File("/proc/self/maps").useLines { lines ->
                    lines.any {
                        it.contains("frida", true) || it.contains("xposed", true) ||
                            it.contains("lsposed", true)
                    }
                }
            } catch (_: Throwable) { false }
        }
        val debuggable =
            (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        return mapOf(
            "root" to root, "emulator" to emulator,
            "hook" to hook, "debuggable" to debuggable,
        )
    }

    private fun networkType(): String? {
        val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
            ?: return null
        val caps = cm.getNetworkCapabilities(cm.activeNetwork ?: return null) ?: return null
        return when {
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cellular"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
            else -> "other" // VPN 打开时通常是 other
        }
    }
}
