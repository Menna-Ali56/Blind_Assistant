package com.example.blind_app

import android.content.res.AssetManager
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileNotFoundException
import java.io.FileOutputStream
import java.util.concurrent.Executors

// Copies bundled Android asset folders to app storage on a background thread
class AssetCopyChannel(private val assets: AssetManager) {
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler(::handleCall)
    }

    private fun handleCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            READ_TEXT_METHOD -> handleReadText(call, result)
            COPY_METHOD -> handleCopyFolder(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleReadText(call: MethodCall, result: MethodChannel.Result) {
        val assetPath = call.argument<String>(ARG_ASSET_PATH)
        if (assetPath.isNullOrBlank()) return result.error(ERR_INVALID_ARGS, MSG_INVALID_ARGS, null)
        executor.execute {
            try {
                val text = assets.open(assetPath).bufferedReader().use { it.readText() }
                mainHandler.post { result.success(text) }
            } catch (_: FileNotFoundException) {
                mainHandler.post { result.success(null) }
            } catch (error: Exception) {
                mainHandler.post { result.error(ERR_COPY_FAILED, error.message, null) }
            }
        }
    }

    private fun handleCopyFolder(call: MethodCall, result: MethodChannel.Result) {
        val assetPath = call.argument<String>(ARG_ASSET_PATH)
        val targetPath = call.argument<String>(ARG_TARGET_PATH)
        if (assetPath.isNullOrBlank() || targetPath.isNullOrBlank()) {
            return result.error(ERR_INVALID_ARGS, MSG_INVALID_ARGS, null)
        }
        executor.execute {
            val started = System.currentTimeMillis()
            try {
                val entries = assets.list(assetPath)
                if (entries.isNullOrEmpty()) {
                    mainHandler.post { result.error(ERR_NOT_FOUND, assetPath, null) }
                    return@execute
                }
                copyRecursively(assetPath, File(targetPath))
                Log.i(TAG, "Copied $assetPath in ${System.currentTimeMillis() - started}ms")
                mainHandler.post { result.success(null) }
            } catch (error: Exception) {
                mainHandler.post { result.error(ERR_COPY_FAILED, error.message, null) }
            }
        }
    }

    private fun copyRecursively(assetPath: String, target: File) {
        val children = assets.list(assetPath)
        if (children.isNullOrEmpty()) {
            target.parentFile?.mkdirs()
            assets.open(assetPath).use { input ->
                FileOutputStream(target).use { output -> input.copyTo(output, BUFFER_SIZE) }
            }
            return
        }
        target.mkdirs()
        for (child in children) copyRecursively("$assetPath/$child", File(target, child))
    }

    companion object {
        const val TAG = "AssetCopyChannel"
        const val CHANNEL_NAME = "com.example.blind_app/asset_copy"
        const val COPY_METHOD = "copyAssetFolder"
        const val READ_TEXT_METHOD = "readAssetText"
        const val ARG_ASSET_PATH = "assetPath"
        const val ARG_TARGET_PATH = "targetPath"
        const val BUFFER_SIZE = 65536
        const val ERR_INVALID_ARGS = "invalid_args"
        const val ERR_NOT_FOUND = "asset_not_found"
        const val ERR_COPY_FAILED = "copy_failed"
        const val MSG_INVALID_ARGS = "Missing asset copy arguments"
    }
}
