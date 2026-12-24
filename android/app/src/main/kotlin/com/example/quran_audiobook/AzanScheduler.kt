package com.example.quran_audiobook

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray

/**
 * Keeps the upcoming prayer instants and arms one exact alarm for the next one.
 * Each alarm arms the following one, so no background Dart code is needed.
 */
object AzanScheduler {
    const val ACTION_FIRE = "com.example.quran_audiobook.AZAN_FIRE"
    const val EXTRA_PRAYER = "prayer"
    const val EXTRA_AT = "at"

    private const val PREFS = "azan"
    private const val KEY_SCHEDULE = "schedule"

    fun save(context: Context, json: String) {
        prefs(context).edit().putString(KEY_SCHEDULE, json).apply()
        scheduleNext(context)
    }

    fun clear(context: Context) {
        prefs(context).edit().remove(KEY_SCHEDULE).apply()
        alarms(context).cancel(alarmIntent(context, Intent()))
    }

    fun canScheduleExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms(context).canScheduleExactAlarms()

    fun scheduleNext(context: Context, after: Long = System.currentTimeMillis()) {
        val json = prefs(context).getString(KEY_SCHEDULE, null) ?: return
        if (!canScheduleExact(context)) return
        val items = JSONArray(json)
        for (i in 0 until items.length()) {
            val item = items.getJSONObject(i)
            val at = item.getLong(EXTRA_AT)
            if (at <= after) continue
            val extras = Intent()
                .putExtra(EXTRA_PRAYER, item.getString(EXTRA_PRAYER))
                .putExtra(EXTRA_AT, at)
            val open = PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_IMMUTABLE,
            )
            // Alarm-clock alarms fire on time even in Doze.
            alarms(context).setAlarmClock(
                AlarmManager.AlarmClockInfo(at, open),
                alarmIntent(context, extras),
            )
            return
        }
    }

    private fun alarmIntent(context: Context, extras: Intent): PendingIntent =
        PendingIntent.getBroadcast(
            context, 0,
            Intent(context, AzanReceiver::class.java).setAction(ACTION_FIRE).putExtras(extras),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun alarms(context: Context) =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
}
