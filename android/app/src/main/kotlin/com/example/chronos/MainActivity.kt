package com.example.chronos

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
	private var sensorManager: SensorManager? = null
	private var ambientSensor: Sensor? = null
	private var lastAmbientTemp: Double? = null
	private val CHANNEL = "chronos/ambient_temperature"

	private val sensorListener = object : SensorEventListener {
		override fun onSensorChanged(event: SensorEvent?) {
			if (event == null) return
			if (event.sensor.type == Sensor.TYPE_AMBIENT_TEMPERATURE) {
				lastAmbientTemp = event.values[0].toDouble()
			}
		}

		override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
	}

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager?
		ambientSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_AMBIENT_TEMPERATURE)

		// Register listener if sensor available
		ambientSensor?.let {
			sensorManager?.registerListener(sensorListener, it, SensorManager.SENSOR_DELAY_NORMAL)
		}

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
			when (call.method) {
				"getAmbientTemperature" -> {
					if (lastAmbientTemp != null) {
						result.success(lastAmbientTemp)
					} else {
						result.success(null)
					}
				}
				else -> result.notImplemented()
			}
		}
	}

	override fun onDestroy() {
		super.onDestroy()
		sensorManager?.unregisterListener(sensorListener)
	}
}
