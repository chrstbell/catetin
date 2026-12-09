package com.duitbulanan.duit_bulanan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Versi ringkas 2x2 dari widget Duit Bulanan. Hanya menampilkan total
 * pengeluaran, progres target, dan sisa budget bulan berjalan.
 */
class DuitWidgetSquareProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { appWidgetId ->
            val views = RemoteViews(context.packageName, R.layout.duit_widget_square).apply {
                setTextViewText(
                    R.id.widget_square_month,
                    widgetData.getString("duit_month", "Bulan ini"),
                )
                setTextViewText(
                    R.id.widget_square_spent,
                    widgetData.getString("duit_spent", "Rp 0"),
                )
                val caption = widgetData.getString("duit_caption", null)
                setTextViewText(
                    R.id.widget_square_caption,
                    if (caption.isNullOrBlank()) "Buka aplikasi" else caption,
                )
                setProgressBar(
                    R.id.widget_square_progress,
                    100,
                    widgetData.getInt("duit_progress", 0),
                    false,
                )

                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    1,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                setOnClickPendingIntent(R.id.widget_square_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
