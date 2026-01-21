extends Node

var time = 0
var besttime = 0
var puntuaciones = [] 
var player_X: float
var player_Y: float
func registrar_y_resetear_puntuacion():
	puntuaciones.append(time)
	if time > besttime:
		besttime = time
	
	time = 0 

func actualizar_mejor_tiempo_UI(etiqueta_mejor_tiempo):
	etiqueta_mejor_tiempo.text = "Best time: " + str(besttime)
