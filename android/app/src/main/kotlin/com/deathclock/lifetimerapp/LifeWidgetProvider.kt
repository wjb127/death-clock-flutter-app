package com.deathclock.lifetimerapp

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Bundle
import android.widget.RemoteViews
import java.text.NumberFormat
import java.util.Calendar
import java.util.TimeZone
import kotlin.math.max
import kotlin.math.min

/**
 * 홈 화면 위젯. 앱이 저장한 생일과 테마를 읽어 100세까지 남은 날을 그린다.
 * 계산은 lib/life_math.dart 의 daysLeft 와 같은 식이다.
 * 자정 직후 알람과 4시간마다의 시스템 갱신으로 앱을 열지 않아도 날짜가 바뀐다.
 */
class LifeWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { draw(context, manager, it) }
        scheduleMidnight(context)
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        draw(context, manager, id)
    }

    override fun onDisabled(context: Context) {
        alarms(context).cancel(midnightIntent(context))
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_MIDNIGHT, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_LOCALE_CHANGED -> updateAll(context)
            else -> super.onReceive(context, intent)
        }
    }

    companion object {
        const val EXTRA_FROM = "from_widget"
        private const val ACTION_MIDNIGHT = "com.deathclock.lifetimerapp.WIDGET_MIDNIGHT"
        private const val TOTAL_DAYS = 36525

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, LifeWidgetProvider::class.java))
            if (ids.isEmpty()) return
            ids.forEach { draw(context, manager, it) }
            scheduleMidnight(context)
        }

        private fun alarms(c: Context) = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        private fun midnightIntent(c: Context): PendingIntent = PendingIntent.getBroadcast(
            c, 1, Intent(c, LifeWidgetProvider::class.java).setAction(ACTION_MIDNIGHT),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        private fun scheduleMidnight(c: Context) {
            val next = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 5); set(Calendar.MILLISECOND, 0)
            }
            // 화면이 꺼져 있으면 깨우지 않고, 다음에 켜질 때 바뀐다.
            alarms(c).set(AlarmManager.RTC, next.timeInMillis, midnightIntent(c))
        }

        /** 앱이 저장한 "1995-03-15T00:00:00.000" 에서 지난 날 수를 센다. 생일이 없으면 null */
        private fun daysLived(c: Context): Int? {
            val saved = prefs(c).getString("flutter.birth_date", null) ?: return null
            val m = Regex("^(\\d{4})-(\\d{2})-(\\d{2})").find(saved) ?: return null
            val (y, mo, d) = m.destructured
            val now = Calendar.getInstance()
            val days = utcDay(now.get(Calendar.YEAR), now.get(Calendar.MONTH), now.get(Calendar.DAY_OF_MONTH)) -
                utcDay(y.toInt(), mo.toInt() - 1, d.toInt())
            return max(0, days.toInt())
        }

        private fun utcDay(y: Int, m: Int, d: Int): Long =
            Calendar.getInstance(TimeZone.getTimeZone("UTC")).run {
                clear(); set(y, m, d); Math.floorDiv(timeInMillis, 86_400_000L)
            }

        // shared_preferences 플러그인이 쓰는 파일
        private fun prefs(c: Context) = c.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

        private fun draw(c: Context, manager: AppWidgetManager, id: Int) {
            val o = manager.getAppWidgetOptions(id)
            val dm = c.resources.displayMetrics
            val portrait = dm.widthPixels <= dm.heightPixels
            fun size(a: String, b: String, fallback: Int): Float {
                val v = o.getInt(if (portrait) a else b, 0)
                return (if (v > 0) v else fallback).toFloat()
            }
            val w = size(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 160)
            val h = size(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 160)
            // 큰 화면에서도 위젯 전송 한도를 넘지 않게 배율을 제한한다.
            val k = min(dm.density, 1000f / max(w, h))
            val lived = daysLived(c)
            val views = RemoteViews(c.packageName, R.layout.life_widget)
            views.setImageViewBitmap(R.id.life_widget_image, render(c, w, h, k, lived))
            views.setContentDescription(
                R.id.life_widget_image,
                if (lived == null) c.getString(R.string.widget_empty)
                else c.getString(R.string.widget_label) + " " + number(max(0, TOTAL_DAYS - lived))
            )
            val open = Intent(c, MainActivity::class.java).putExtra(EXTRA_FROM, true)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            views.setOnClickPendingIntent(
                R.id.life_widget_image,
                PendingIntent.getActivity(c, 0, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            )
            manager.updateAppWidget(id, views)
        }

        private fun number(n: Int) = NumberFormat.getIntegerInstance().format(n)

        private class Look(val bg: Long, val fg: Long, val sub: Long, val accent: Long, val past: Long, val future: Long, val font: String)

        // 색은 lib/life_theme.dart 와 같다.
        private fun look(id: String?) = when (id) {
            "red" -> Look(0xFFE3271B, 0xFF120504, 0xFF360A06, 0xFF120504, 0xFF120504, 0xFFB3170D, "LTNumber")
            "day" -> Look(0xFF78B7D8, 0xFF14232E, 0xFF14232E, 0xFF22372F, 0xFF22372F, 0x66FFFFFF, "LTDay")
            "board" -> Look(0xFF171A19, 0xFFF2EEE2, 0xFFC3C1B5, 0xFFE3B341, 0xFFE3B341, 0xFF4B504C, "LTFlap")
            "rings" -> Look(0xFFD5DED0, 0xFF20301F, 0xFF465644, 0xFF845330, 0xFF845330, 0xFFAFBCA9, "LTSerif")
            "paper" -> Look(0xFFFFFFFF, 0xFF161616, 0xFF555555, 0xFFC62828, 0xFF161616, 0xFFDCDCDC, "LTSans-ExtraBold")
            else -> Look(0xFF0E0A0A, 0xFFFFFFFF, 0xFFB9AEAD, 0xFFF0382B, 0xFFA32A22, 0xFF443A39, "LTSans-ExtraBold")
        }

        private fun font(c: Context, name: String): Typeface = try {
            Typeface.createFromAsset(c.assets, "flutter_assets/assets/fonts/$name.ttf")
        } catch (e: RuntimeException) {
            Typeface.DEFAULT_BOLD
        }

        private fun render(c: Context, w: Float, h: Float, k: Float, lived: Int?): Bitmap {
            val bmp = Bitmap.createBitmap(max(1, (w * k).toInt()), max(1, (h * k).toInt()), Bitmap.Config.ARGB_8888)
            val g = Canvas(bmp)
            g.scale(k, k)
            val theme = prefs(c).getString("flutter.theme_id", null)
            val t = look(theme)
            val p = Paint(Paint.ANTI_ALIAS_FLAG)
            val box = RectF(0f, 0f, w, h)
            g.clipPath(Path().apply { addRoundRect(box, 22f, 22f, Path.Direction.CW) })
            p.color = t.bg.toInt()
            if (theme == "day") p.shader = LinearGradient(0f, 0f, 0f, h, 0xFF78B7D8.toInt(), 0xFFF7DDB4.toInt(), Shader.TileMode.CLAMP)
            g.drawRect(box, p)
            p.shader = null

            val pad = 14f
            val inner = w - pad * 2
            fun fit(s: String, maxW: Float, size: Float) {
                p.textSize = size
                val m = p.measureText(s)
                if (m > maxW) p.textSize = size * maxW / m
            }

            val label = Paint(Paint.ANTI_ALIAS_FLAG)
            p.typeface = font(c, "LTSans-SemiBold")
            p.color = t.sub.toInt()
            if (lived == null) {
                p.color = t.fg.toInt()
                val s = c.getString(R.string.widget_empty)
                fit(s, inner, 16f)
                g.drawText(s, pad, h / 2 + 6, p)
                return bmp
            }
            val title = c.getString(R.string.widget_label)
            fit(title, inner, 13f)
            g.drawText(title, pad, pad + 12, p)

            val dots = h >= 112 && theme != "red" && theme != "board"
            val cols = if (w >= 230) 25 else 20
            val rows = 100 / cols
            val step = inner / cols
            val footer = if (dots) min(step, 11f) * rows else 10f
            val footTop = h - pad - footer

            // 숫자
            val n = number(max(0, TOTAL_DAYS - lived))
            p.typeface = font(c, t.font)
            p.color = t.fg.toInt()
            val room = footTop - (pad + 18) - 8
            fit(n, inner, min(room * 1.25f, 96f))
            val b = android.graphics.Rect()
            p.getTextBounds(n, 0, n.length, b)
            if (b.height() > room) {
                p.textSize = p.textSize * room / b.height()
                p.getTextBounds(n, 0, n.length, b)
            }
            g.drawText(n, pad - b.left, pad + 18 + (room + b.height()) / 2, p)

            // 점 하나가 한 해, 또는 지나온 만큼의 막대
            val age = lived / 365.25f
            if (dots) {
                val gy = footer / rows
                val r = min(step, gy) * .34f
                for (i in 0 until 100) {
                    val now = i == age.toInt()
                    label.color = (if (now) t.accent else if (i < age) t.past else t.future).toInt()
                    g.drawCircle(pad + (i % cols + .5f) * step, footTop + (i / cols + .5f) * gy, if (now) r * 1.45f else r, label)
                }
            } else {
                label.color = t.future.toInt()
                g.drawRect(pad, footTop + 2, pad + inner, footTop + 10, label)
                label.color = t.past.toInt()
                g.drawRect(pad, footTop + 2, pad + inner * min(1f, age / 100), footTop + 10, label)
            }
            return bmp
        }
    }
}
