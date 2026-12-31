package com.follow.clash.plugins

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.telephony.TelephonyManager
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** 通道 xboard/keepalive：机型信息、自启动页面、应用详情页、账户提醒通知。 */
class XboardKeepAlivePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {

    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "xboard/keepalive")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) { activity = binding.activity }
    override fun onDetachedFromActivityForConfigChanges() { activity = null }
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) { activity = binding.activity }
    override fun onDetachedFromActivity() { activity = null }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "romInfo" -> result.success(
                mapOf(
                    "manufacturer" to Build.MANUFACTURER,
                    "brand" to Build.BRAND,
                    "model" to Build.MODEL,
                    "sdk" to Build.VERSION.SDK_INT,
                ),
            )
            "isIgnoringBatteryOptimizations" -> result.success(
                context.getSystemService(PowerManager::class.java)
                    ?.isIgnoringBatteryOptimizations(context.packageName) ?: false,
            )
            "requestIgnoreBatteryOptimizations" -> result.success(requestIgnore())
            "openAutoStartSettings" -> result.success(
                when {
                    autoStartIntents().any { start(it) } -> "autostart"
                    start(detailsIntent()) -> "details"
                    else -> "none"
                },
            )
            "openAppDetails" -> result.success(start(detailsIntent()))
            "areNotificationsEnabled" -> result.success(canNotify())
            "notify" -> result.success(notify(call))
            // 第 12 轮：退出登录 / 换账号时清掉上一个账号的提醒（到期、流量、支付成功、公告），
            // 不让别人在通知栏看到，也避免点开后只看到登录页
            "cancelAccountNotifications" -> result.success(cancelAccountNotifications())
            // 第 7 轮：SIM 卡国家（不需要任何权限），只在系统语言 App 不支持时用来猜语言
            "simCountry" -> result.success(simCountry())
            // 第 11 轮：礼品卡「分享给朋友」——系统分享面板（微信 / QQ / Telegram …）
            "shareText" -> result.success(
                start(
                    Intent.createChooser(
                        Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, call.argument<String>("text") ?: "")
                            call.argument<String>("subject")?.let { putExtra(Intent.EXTRA_SUBJECT, it) }
                        },
                        call.argument<String>("title"),
                    ),
                ),
            )
            else -> result.notImplemented()
        }
    }

    private fun simCountry(): String? = try {
        val tm = context.getSystemService(TelephonyManager::class.java)
        (tm?.simCountryIso?.takeIf { it.isNotBlank() } ?: tm?.networkCountryIso)?.uppercase()
    } catch (_: Exception) { null }

    // 兜底用；正常情况下 Dart 侧走 FlClash 的 BatteryPlugin
    @SuppressLint("BatteryLife")
    private fun requestIgnore(): Boolean =
        start(Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:${context.packageName}"))) ||
            start(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))

    private fun start(intent: Intent): Boolean {
        val a = activity
        if (a == null) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            (a ?: context).startActivity(intent)
            true
        } catch (_: Exception) { // ActivityNotFound / SecurityException（未导出的页面）
            false
        }
    }

    private fun detailsIntent() =
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:${context.packageName}"))

    private fun cmp(pkg: String, cls: String) = Intent().setComponent(ComponentName(pkg, cls))

    /** 各家「自启动管理」页面，按顺序尝试，系统版本不同页面名不同。 */
    private fun autoStartIntents(): List<Intent> {
        val m = "${Build.MANUFACTURER} ${Build.BRAND}".lowercase()
        val pkg = context.packageName
        return when {
            listOf("xiaomi", "redmi", "poco").any { it in m } -> listOf(
                cmp("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
                Intent("miui.intent.action.APP_PERM_EDITOR").putExtra("extra_pkgname", pkg),
            )
            "honor" in m -> listOf(
                cmp("com.hihonor.systemmanager", "com.hihonor.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
                cmp("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
            )
            "huawei" in m -> listOf(
                cmp("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
                cmp("com.huawei.systemmanager", "com.huawei.systemmanager.appcontrol.activity.StartupAppControlActivity"),
                cmp("com.huawei.systemmanager", "com.huawei.systemmanager.optimize.process.ProtectActivity"),
            )
            "oneplus" in m -> listOf(
                cmp("com.oneplus.security", "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity"),
                cmp("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
            )
            listOf("oppo", "realme").any { it in m } -> listOf(
                cmp("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
                cmp("com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity"),
                cmp("com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity"),
            )
            listOf("vivo", "iqoo").any { it in m } -> listOf(
                cmp("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"),
                cmp("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager"),
                cmp("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"),
            )
            "meizu" in m -> listOf(
                Intent("com.meizu.safe.security.SHOW_APPSEC")
                    .addCategory(Intent.CATEGORY_DEFAULT)
                    .putExtra("packageName", pkg),
            )
            "samsung" in m -> listOf(
                cmp("com.samsung.android.sm_cn", "com.samsung.android.sm.ui.ram.AutoRunActivity"),
                cmp("com.samsung.android.lool", "com.samsung.android.sm.battery.ui.BatteryActivity"),
                cmp("com.samsung.android.sm_cn", "com.samsung.android.sm.battery.ui.BatteryActivity"),
            )
            else -> emptyList()
        }
    }

    private fun canNotify(): Boolean {
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) return false
        return NotificationManagerCompat.from(context).areNotificationsEnabled()
    }

    @SuppressLint("MissingPermission", "DiscouragedApi")
    private fun notify(call: MethodCall): Boolean {
        if (!canNotify()) return false
        if (Build.VERSION.SDK_INT >= 26) {
            context.getSystemService(NotificationManager::class.java)?.createNotificationChannel(
                NotificationChannel(CHANNEL, "账户提醒", NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = "套餐到期、流量不足、支付成功、新公告"
                },
            )
        }
        val id = call.argument<Int>("id") ?: 7100
        val title = call.argument<String>("title") ?: ""
        val body = call.argument<String>("body") ?: ""
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)?.apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val pending = launch?.let {
            PendingIntent.getActivity(context, id, it, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }
        // 状态栏小图标：用 FlClash 常驻通知同一个单色图标，找不到就用 App 图标
        val icon = context.resources.getIdentifier("ic_service", "drawable", context.packageName)
            .takeIf { it != 0 } ?: context.applicationInfo.icon
        val n = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(icon)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .setContentIntent(pending)
            .build()
        return try {
            NotificationManagerCompat.from(context).notify(id, n)
            true
        } catch (_: SecurityException) {
            false
        }
    }

    private fun cancelAccountNotifications(): Boolean = try {
        val nm = NotificationManagerCompat.from(context)
        // ids used by notify(): 7101 到期 / 7102 流量 / 7103 订单 / 7200..7200+0x7ff 公告
        for (id in 7101..7103) nm.cancel(id)
        for (id in 7200..(7200 + 0x7ff)) nm.cancel(id)
        true
    } catch (_: Exception) {
        false
    }

    private companion object {
        const val CHANNEL = "xboard_account"
    }
}
