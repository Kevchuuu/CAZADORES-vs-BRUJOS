/* 
    Este archivo define las fases de juego que controlan el flujo de la partida como extensiones de la sección SeccionPartida
*/
class FaseDeJuego {
    const director
    const gestorPartida
    const turnoActual
}

class FaseRobo inherits FaseDeJuego{
    method initialize(){
        turnoActual.gestorDeAcciones().roboDeCartas()
    }
}
class FaseSeleccionCarta inherits FaseDeJuego{
    method initialize(){
        turnoActual.gestorDeAcciones().seleccionDeCarta()
    }
}

class FaseResolucion inherits FaseDeJuego{
    const cartaJugada
    const dado

    method initialize(){
        if (cartaJugada.requiereDado()){
            self.resolverConDado()
        }
        else {
            self.resolverSinDado()
        }
    }

    method resolverConDado(){
        const valorDado = turnoActual.gestorDeAcciones().tirarDado(dado)
        // tira el dado y espera 4.5 segundos para continuar. Asi, le da tiempo al dado de hacer su animación
        director.agendarEvento(4500, {self.resolverJugada(valorDado)})
    }

    method resolverSinDado(){
        self.resolverJugada(0)
    }

    method resolverJugada(valorDado){
        cartaJugada.aplicarEfecto(valorDado, turnoActual, turnoActual.contrincante(), director)
        turnoActual.gestorDeAcciones().esperarLectura() // En el caso del humano, espera a que presione enter. En el caso de la IA, espera 5 segundos y continua.
    }
}

class FaseEvaluarContinuidad inherits FaseDeJuego{
    const jugador1
    const jugador2

    const predicadoJugadorMuerto = { jugador => !jugador.estaVivo() }

    method coleccionJugadores() = [jugador1, jugador2]

    method initialize(){
        if (self.coleccionJugadores().any(predicadoJugadorMuerto)) {
            gestorPartida.gano(self.coleccionJugadores().find({jugador => jugador.estaVivo()})) // Llama al método gano pasándole como parámetro el jugador que está vivo
        }
        else {
            gestorPartida.siguienteRonda()
        }
    }
}