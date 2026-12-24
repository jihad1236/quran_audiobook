package com.example.quran_audiobook

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

/** Plays the azan when an alarm fires; re-arms after reboot, update or clock changes. */
class AzanReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != AzanScheduler.ACTION_FIRE) {
            AzanScheduler.scheduleNext(context)
            return
        }
        val at = intent.getLongExtra(AzanScheduler.EXTRA_AT, 0)
        val service = Intent(context, AzanService::class.java)
            .putExtra(AzanScheduler.EXTRA_PRAYER, intent.getStringExtra(AzanScheduler.EXTRA_PRAYER))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(service)
        } else {
            context.startService(service)
        }
        AzanScheduler.scheduleNext(context, maxOf(at, System.currentTimeMillis()))
    }
}
