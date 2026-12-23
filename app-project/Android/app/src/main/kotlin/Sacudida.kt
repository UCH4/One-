package login.swift

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import kotlin.math.sqrt

/// Detecta cuando se sacude el teléfono: dos sacudones fuertes en menos de un segundo.
/// En la beta abre el reporte de Firebase con una captura de la pantalla (ver MainActivity).
internal class Sacudida(contexto: Context, private val alSacudir: () -> Unit) : SensorEventListener {
    private val sensores = contexto.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    // Cuándo fue el último sacudón y cuántos van seguidos.
    private var ultimoSacudon = 0L
    private var sacudones = 0
    // Cuándo se abrió el último reporte: como mucho uno cada 5 segundos.
    private var ultimoReporte = 0L

    fun empezar() {
        sensores.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)?.let { sensores.registerListener(this, it, SensorManager.SENSOR_DELAY_UI) }
    }

    fun parar() = sensores.unregisterListener(this)

    override fun onSensorChanged(evento: SensorEvent) {
        val x = evento.values[0]
        val y = evento.values[1]
        val z = evento.values[2]
        // Cuántas veces la gravedad: quieto da 1; un sacudón fuerte, más de 2,7.
        val fuerza = sqrt(x * x + y * y + z * z) / SensorManager.GRAVITY_EARTH
        if (fuerza < 2.7f) return
        val ahora = System.currentTimeMillis()
        // Varias lecturas del mismo movimiento cuentan como un solo sacudón.
        if (ahora - ultimoSacudon < 150) return
        if (ahora - ultimoSacudon > 1000) sacudones = 0
        ultimoSacudon = ahora
        sacudones++
        if (sacudones >= 2 && ahora - ultimoReporte > 5000) {
            ultimoReporte = ahora
            sacudones = 0
            alSacudir()
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, precision: Int) {}
}
