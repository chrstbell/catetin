package com.duitbulanan.duit_bulanan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Widget homescreen yang menampilkan total pengeluaran bulan berjalan dan
 * progres target hemat. Data ditulis dari sisi Flutter lewat HomeWidget.
 */
class DuitWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { appWidgetId ->
            val views = RemoteViews(context.packageName, R.layout.duit_widget).apply {
                setTextViewText(
                    R.id.widget_month,
                    widgetData.getString("duit_month", "Bulan ini"),
                )
                setTextViewText(
                    R.id.widget_spent,
                    widgetData.getString("duit_spent", "Rp 0"),
                )
                setTextViewText(
                    R.id.widget_income,
                    widgetData.getString("duit_income", "Rp 0"),
                )
                val goal = widgetData.getString("duit_goal", null)
                setTextViewText(
                    R.id.widget_goal,
                    if (goal.isNullOrBlank() || goal == "Belum diatur") {
                        "Target: -"
                    } else {
                        "Target $goal"
                    },
                )
                setTextViewText(
                    R.id.widget_caption,
                    widgetData.getString("duit_caption", "Buka aplikasi"),
                )
                setProgressBar(
                    R.id.widget_progress,
                    100,
                    widgetData.getInt("duit_progress", 0),
                    false,
                )

                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
