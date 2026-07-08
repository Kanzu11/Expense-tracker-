package com.example.expensetracker.expense_tracker

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews

class HomeScreenWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (appWidgetId in appWidgetIds) {
            val widgetData: SharedPreferences = context.getSharedPreferences("HomeWidgetSharedPreferences", Context.MODE_PRIVATE)
            
            val currency = widgetData.getString("widget_currency", "$") ?: "$"
            val spending = widgetData.getFloat("widget_monthly_spending", 0f)
            val budget = widgetData.getFloat("widget_monthly_budget", 2000f)
            val remaining = widgetData.getFloat("widget_remaining_budget", 2000f)

            // Inflate widget layout
            val views = RemoteViews(context.packageName, R.layout.home_screen_widget)
            
            // Set text views
            views.setTextViewText(R.id.widget_spent_text, String.format("%s%.2f", currency, spending))
            views.setTextViewText(R.id.widget_remaining_text, String.format("%s%.2f remaining", currency, remaining))

            // Update Progress bar
            val progressPercent = if (budget > 0) ((spending / budget) * 100).toInt() else 0
            views.setProgressBar(R.id.widget_progress_bar, 100, progressPercent, false)

            // Setup intent to launch the app
            val intent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            views.setOnClickPendingIntent(R.id.widget_container, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
