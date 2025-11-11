package com.example.widget_fawaid

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

class QuoteWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val remoteViews = RemoteViews(context.packageName, R.layout.quote_widget).apply {
                val quote =
                    widgetData.getString("widget_quote_text", context.getString(R.string.app_name))
                val source = widgetData.getString("widget_quote_source", "Widget Fawaid")
                val imagePath = widgetData.getString("widget_quote_image_path", null)

                setTextViewText(R.id.widget_quote_text, quote)
                setTextViewText(R.id.widget_quote_source, source)

                if (imagePath != null && File(imagePath).exists()) {
                    setImageViewBitmap(
                        R.id.widget_background,
                        BitmapFactory.decodeFile(imagePath),
                    )
                    setViewVisibility(R.id.widget_background, View.VISIBLE)
                } else {
                    setViewVisibility(R.id.widget_background, View.GONE)
                }

                val tapIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                )
                setOnClickPendingIntent(R.id.widget_text_container, tapIntent)

                val refreshIntent = HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("widget-fawaid://refresh"),
                )
                setOnClickPendingIntent(R.id.widget_container, refreshIntent)
            }

            appWidgetManager.updateAppWidget(widgetId, remoteViews)
        }
    }
}
