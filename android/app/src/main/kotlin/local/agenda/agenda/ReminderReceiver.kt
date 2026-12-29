package local.agenda.agenda

import android.app.*
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = update(context)

    companion object {
        private const val CHANNEL = "agenda_reminders"
        private const val FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT

        // Keep only the next alarm in Android. The sorted queue survives process death and reboot.
        fun update(context: Context, replacement: JSONArray? = null) {
            val prefs = context.getSharedPreferences("reminders", Context.MODE_PRIVATE)
            val queue = replacement ?: JSONArray(prefs.getString("pending", "[]"))
            val alarms = context.getSystemService(AlarmManager::class.java)
            val wake = PendingIntent.getBroadcast(context, 0, Intent(context, ReminderReceiver::class.java), FLAGS)
            val manager = context.getSystemService(NotificationManager::class.java)
            if (Build.VERSION.SDK_INT >= 26) {
                manager.createNotificationChannel(NotificationChannel(CHANNEL, "日程与任务提醒", NotificationManager.IMPORTANCE_HIGH))
            }
            val now = System.currentTimeMillis()
            val sent = prefs.getStringSet("sent", emptySet()).orEmpty()
                .filter { it.substringBefore(':').toLong() > now - 60000 }.toMutableSet()
            val remaining = JSONArray()
            for (i in 0 until queue.length()) {
                val item = queue.getJSONObject(i)
                val at = item.getLong("at")
                val id = item.getString("id")
                if (at > now) {
                    remaining.put(item)
                } else if ((replacement == null || at > now - 60000) &&
                    manager.areNotificationsEnabled() && sent.add("$at:$id")) {
                    val launch = PendingIntent.getActivity(context, 0,
                        Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP), FLAGS)
                    @Suppress("DEPRECATION")
                    val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, CHANNEL)
                                  else Notification.Builder(context)
                    manager.notify(id, 1, builder.setSmallIcon(android.R.drawable.ic_popup_reminder)
                        .setContentTitle("Agenda").setContentText(item.getString("title"))
                        .setAutoCancel(true).setContentIntent(launch).build())
                }
            }
            prefs.edit().putString("pending", remaining.toString()).putStringSet("sent", sent).apply()
            if (remaining.length() == 0) alarms.cancel(wake)
            else alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, remaining.getJSONObject(0).getLong("at"), wake)
        }
    }
}
