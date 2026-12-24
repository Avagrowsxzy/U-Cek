package id.ucek.ucek

import android.appwidget.AppWidgetManager
import android.content.Context
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class UcekWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.ucek_widget).apply {
                val action = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.widget_container, action)

                setTextViewText(R.id.widget_balance, widgetData.getString("balance", "Rp0"))
                setTextViewText(R.id.widget_today, widgetData.getString("today", "Rp0"))

                val addIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("ucek://add"),
                )
                setOnClickPendingIntent(R.id.widget_add, addIntent)

                val scanIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("ucek://scan"),
                )
                setOnClickPendingIntent(R.id.widget_scan, scanIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
