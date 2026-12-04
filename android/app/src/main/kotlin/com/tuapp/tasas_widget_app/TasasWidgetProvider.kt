package com.tuapp.tasas_widget_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class TasasWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val bcvUsd = (widgetData.getString("bcv_usd", "--") ?: "--").replace('.', ',')
        val bcvEur = (widgetData.getString("bcv_eur", "--") ?: "--").replace('.', ',')
        val usdt = (widgetData.getString("usdt", "--") ?: "--").replace('.', ',')

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.tasas_widget_layout).apply {
                val launchIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java
                )
                setOnClickPendingIntent(R.id.widget_container, launchIntent)

                setTextViewText(R.id.tv_bcv_usd, "Bs. $bcvUsd")
                setTextViewText(R.id.tv_bcv_eur, "Bs. $bcvEur")
                setTextViewText(R.id.tv_usdt, "Bs. $usdt")
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
