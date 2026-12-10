package com.duitbulanan.duit_bulanan

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val updateChannel = "duit_bulanan/update"
    private val storageChannel = "duit_bulanan/storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, storageChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "appStorage" -> {
                        // Hitung di background supaya folder cache yang besar
                        // tidak membuat UI tersendat.
                        Thread {
                            try {
                                val dataDir = File(applicationInfo.dataDir)
                                val apkBytes = File(applicationInfo.sourceDir).length()
                                val cacheBytes =
                                    dirBytes(cacheDir) + dirBytes(File(dataDir, "code_cache"))
                                val dataBytes = dirBytes(File(dataDir, "files")) +
                                    dirBytes(File(dataDir, "databases")) +
                                    dirBytes(File(dataDir, "shared_prefs")) +
                                    dirBytes(File(dataDir, "no_backup"))
                                val deviceTotal = try {
                                    StatFs(dataDir.path).totalBytes
                                } catch (_: Exception) {
                                    0L
                                }
                                runOnUiThread {
                                    result.success(
                                        mapOf(
                                            "app" to apkBytes,
                                            "data" to dataBytes,
                                            "cache" to cacheBytes,
                                            "deviceTotal" to deviceTotal,
                                        ),
                                    )
                                }
                            } catch (error: Exception) {
                                runOnUiThread {
                                    result.error("storage_failed", error.message, null)
                                }
                            }
                        }.start()
                    }

                    "clearCache" -> Thread {
                        try {
                            val dataDir = File(applicationInfo.dataDir)
                            val codeCache = File(dataDir, "code_cache")
                            val freed = dirBytes(cacheDir) + dirBytes(codeCache)
                            cacheDir?.deleteRecursively()
                            codeCache.deleteRecursively()
                            runOnUiThread { result.success(freed) }
                        } catch (_: Exception) {
                            runOnUiThread { result.success(0L) }
                        }
                    }.start()

                    "clearData" -> Thread {
                        try {
                            val dataDir = File(applicationInfo.dataDir)
                            for (name in listOf(
                                "files",
                                "databases",
                                "shared_prefs",
                                "no_backup",
                                "app_webview",
                            )) {
                                File(dataDir, name).deleteRecursively()
                            }
                            File(dataDir, "code_cache").deleteRecursively()
                            cacheDir?.deleteRecursively()
                            runOnUiThread {
                                result.success(true)
                                // Mulai ulang aplikasi supaya sesi login dan
                                // pengaturan benar-benar kembali ke awal.
                                Handler(Looper.getMainLooper()).postDelayed({
                                    val intent = packageManager
                                        .getLaunchIntentForPackage(packageName)
                                    if (intent != null) {
                                        intent.addFlags(
                                            Intent.FLAG_ACTIVITY_NEW_TASK or
                                                Intent.FLAG_ACTIVITY_CLEAR_TASK,
                                        )
                                        startActivity(intent)
                                    }
                                    Runtime.getRuntime().exit(0)
                                }, 700)
                            }
                        } catch (error: Exception) {
                            runOnUiThread {
                                result.error("clear_failed", error.message, null)
                            }
                        }
                    }.start()

                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, updateChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canInstall" -> {
                        val allowed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            packageManager.canRequestPackageInstalls()
                        } else {
                            true
                        }
                        result.success(allowed)
                    }

                    "openInstallSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$packageName"),
                            )
                            startActivity(intent)
                        }
                        result.success(true)
                    }

                    "installApk" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.error("invalid_path", "Path APK kosong.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val file = File(path)
                            if (!file.exists()) {
                                result.error("missing_file", "File APK tidak ditemukan.", null)
                                return@setMethodCallHandler
                            }
                            val uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file,
                            )
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(
                                    uri,
                                    "application/vnd.android.package-archive",
                                )
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (error: Exception) {
                            result.error(
                                "install_failed",
                                error.message ?: "Gagal membuka pemasang APK.",
                                null,
                            )
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun dirBytes(file: File?): Long {
        if (file == null || !file.exists()) return 0L
        if (file.isFile) return file.length()
        return file.listFiles()?.sumOf { dirBytes(it) } ?: 0L
    }
}
