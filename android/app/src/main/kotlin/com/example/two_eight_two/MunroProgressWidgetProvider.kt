package com.example.two_eight_two

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Home screen widget showing how many of the 282 munros the user has bagged.
 *
 * The count is written by the Flutter app (HomeWidgetRepository) whenever the
 * user's completions change; this provider only reads and renders it.
 */
class MunroProgressWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val hasData = widgetData.contains(KEY_COMPLETED)
        val total = widgetData.getInt(KEY_TOTAL, DEFAULT_TOTAL).takeIf { it > 0 } ?: DEFAULT_TOTAL
        val completed = widgetData.getInt(KEY_COMPLETED, 0).coerceIn(0, total)

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.munro_progress_widget).apply {
                setOnClickPendingIntent(
                    R.id.widget_container,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )

                setTextViewText(R.id.widget_total, context.getString(R.string.munro_widget_total, total))
                setProgressBar(R.id.widget_progress, total, completed, false)

                if (hasData) {
                    setTextViewText(R.id.widget_count, completed.toString())
                    setTextViewText(R.id.widget_subtitle, subtitle(context, completed, total))
                    setViewVisibility(R.id.widget_progress, View.VISIBLE)
                } else {
                    setTextViewText(R.id.widget_count, context.getString(R.string.munro_widget_no_data_count))
                    setTextViewText(R.id.widget_subtitle, context.getString(R.string.munro_widget_no_data))
                    setViewVisibility(R.id.widget_progress, View.INVISIBLE)
                }
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun subtitle(context: Context, completed: Int, total: Int): String {
        val remaining = total - completed
        return if (remaining == 0) {
            context.getString(R.string.munro_widget_complete)
        } else {
            context.resources.getQuantityString(R.plurals.munro_widget_remaining, remaining, remaining)
        }
    }

    companion object {
        // Must match HomeWidgetRepository in lib/repos/home_widget_repository.dart.
        private const val KEY_COMPLETED = "munros_completed"
        private const val KEY_TOTAL = "munros_total"
        private const val DEFAULT_TOTAL = 282
    }
}
