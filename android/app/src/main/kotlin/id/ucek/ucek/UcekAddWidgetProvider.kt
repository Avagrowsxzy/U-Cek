package id.ucek.ucek

import android.appwidget.AppWidgetManager
import android.content.Context
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/// Widget 2x2: menekan seluruh tile langsung membuka sheet "Tambah transaksi".
class UcekAddWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.ucek_add_widget).apply {
                setTextViewText(R.id.widget_balance, widgetData.getString("balance", "Rp0"))

                val addIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("ucek://add"),
                )
                setOnClickPendingIntent(R.id.widget_container, addIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
