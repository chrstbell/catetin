package com.duitbulanan.duit_bulanan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import android.util.TypedValue
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Widget kotak 2x2: total pengeluaran bulan berjalan, bulan, dan progres
 * budget. Ukuran kartu dipaksa persegi (sisi terkecil area widget) supaya
 * tidak memanjang mengikuti sel launcher yang tidak simetris.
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
                    R.id.widget_square_spent,
                    widgetData.getString("duit_spent_compact", "Rp 0"),
                )
                setTextViewText(
                    R.id.widget_square_month,
                    widgetData.getString("duit_month", "Bulan ini"),
                )
                setTextViewText(
                    R.id.widget_square_caption,
                    widgetData.getString("duit_caption", "Buka aplikasi"),
                )
                setProgressBar(
                    R.id.widget_square_progress,
                    100,
                    widgetData.getInt("duit_progress", 0),
                    false,
                )

                // Bikin kartu benar-benar persegi di dalam sel 2x2.
                val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
                val widthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                val heightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)
                val sideDp = minOf(widthDp, heightDp)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && sideDp > 0) {
                    setViewLayoutWidth(
                        R.id.widget_square_card,
                        sideDp.toFloat(),
                        TypedValue.COMPLEX_UNIT_DIP,
                    )
                    setViewLayoutHeight(
                        R.id.widget_square_card,
                        sideDp.toFloat(),
                        TypedValue.COMPLEX_UNIT_DIP,
                    )
                }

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
