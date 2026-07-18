import visual.Visual
import fondos.Fondo
import elementos-del-juego.slots.*
/* 
    Al comenzar cada fase de partida, el objeto Fase le delega la responsabilidad de accionar a la instancia de GestorDeAcciones almacenados en cada
    instancia en la clase Jugador. De esta forma, al gestorPartida (clase Fase) no le interesa de quien es el turno, las fases son las mismas
    para cada jugador. Los que definen la diferencia en la forma de jugar (esperar tecla o jugar de forma automática) son los gestores de acciones.
    De otra forma, habría que usar if para detectar si un jugador es humano o es IA y en base a eso definir su comportamiento, lo cual rompe con el polimorfismo.
*/

class GestorDeAcciones{
    const fondoInspeccion = new Fondo(imagen = "fondoInspeccionCarta.png")
    const cartaInspeccionada = new Visual(position = slotCartaInspeccion.pos())

    var jugador = null
    const director
    var gestorPartida = null

    var accionActual = null

    method ligarAJugador(unJugador){ // En el initialize del jugador, se llama a este método para que esta clase conozca al jugador y lo pueda controlar.
        jugador = unJugador
    }
    method ligarAGestorPartida(gestor){ // En el initialize del jugador, se llama a este método para que esta clase conozca al jugador y lo pueda controlar.
        gestorPartida = gestor
    }

    method jugador() = jugador

    method accionAlAgarrarCarta(carta, posicion)

    method accionActual() = accionActual
    method roboDeCartas()
    method seleccionDeCarta()
    method tirarDado(dado) = dado.tirarDado(self.obtenerCarasDado())
    method esperarLectura(){
        accionActual = new AccionEsperarLectura(director = director, gestorDeAcciones = self)
    }
    method obtenerCarasDado()

    method ejecutarRoboDeCartas(){
        const tiempoDeEspera = (3 - jugador.cartasEnMano().size()) * 500 + 500
        jugador.robarCartas()
        director.agendarEvento(tiempoDeEspera, {gestorPartida.seRobaronCartas()}) // Espera a que se terminen de repartir las cartas
    }
    method observarCarta(nro){
        const cartaAObservar = jugador.cartasEnMano().get(nro)
        cartaInspeccionada.imagen(cartaAObservar.imagenGrande())
        fondoInspeccion.agregarALaPantalla()
        cartaInspeccionada.agregarALaPantalla()
    }
    method usarCarta(nro){
        self.cancelarInspeccion() // Deja de mostrar la carta si se está inspeccionando (caso del jugador humano)
        const cartaJugada = jugador.cartasEnMano().get(nro)
        jugador.jugarCarta(cartaJugada)
        gestorPartida.jugoCarta(cartaJugada)
    }
    method cancelarInspeccion(){
        fondoInspeccion.quitarDeLaPantalla()
        cartaInspeccionada.quitarDeLaPantalla()
        cartaInspeccionada.imagen(null)
    }
    method perderTurno(){
        gestorPartida.pasarTurno()
    }
    method lecturaFinalizada(){
        gestorPartida.lecturaFinalizada()
    }
}

class GestorDeAccionesHumano inherits GestorDeAcciones{
    override method roboDeCartas(){
        jugador.reordenarCartas()
        if (!jugador.puedeJugar()){
            jugador.restarTurnoPerdido()
            self.perderTurno()
        }
        else {
            accionActual = new AccionRoboDeCartasHumano(director = director, gestorDeAcciones = self)
        }
    }
    override method seleccionDeCarta(){
        accionActual = new AccionElegirCartaHumano(director = director, gestorDeAcciones = self)
    }
    override method obtenerCarasDado() = [ 1, 2, 3, 4, 5, 6 ] // La tirada humana se hace con probabilidades iguales para cada número

    override method accionAlAgarrarCarta(carta, posicion){
        carta.mostrarCarta(posicion, carta.imagenFrente())
    }
}

class GestorDeAccionesIA inherits GestorDeAcciones{
    override method roboDeCartas(){
        jugador.reordenarCartas()
        if (!jugador.puedeJugar()){
            jugador.restarTurnoPerdido()
            self.perderTurno()
        }
        else {
            accionActual = new AccionRoboDeCartasIA(director = director, gestorDeAcciones = self)
        }
    }
    override method seleccionDeCarta(){
        accionActual = new AccionElegirCartaIA(director = director, gestorDeAcciones = self)
    }
    override method obtenerCarasDado() = director.dificultad().dadoPonderado() // La tirada de la IA se hace con probabilidades según la dificultad elegida
    
    override method accionAlAgarrarCarta(carta, posicion){
        carta.mostrarCarta(posicion, carta.imagenDorso())
    }
}

// La clase AccionDeJuego define la superclase para cada movimiento dentro del juego, diferenciado posteriormente entre jugador humano e IA.
class AccionDeJuego{
    const director
    const gestorDeAcciones

    method presionoUno(){}
    method presionoDos(){}
    method presionoTres(){}
    method presionoM(){}
    method presionoEnter(){}
    method presionoC(){}
}

class AccionRoboDeCartasHumano inherits AccionDeJuego{
    method initialize(){
        director.mostrarEvento("Presioná <M> para robar cartas.")
    }

    override method presionoM(){ // Cuando el jugador presiona M, roba cartas y continua la partida
        gestorDeAcciones.ejecutarRoboDeCartas()
    }
}

class AccionRoboDeCartasIA inherits AccionDeJuego{
    method initialize(){
        director.mostrarEvento("Es el turno de " + gestorDeAcciones.jugador().nombre())
        director.agendarEvento(2000, { gestorDeAcciones.ejecutarRoboDeCartas() }) // Despues de 2 segundos, roba cartas automáticamente
    }
}

class AccionElegirCartaHumano inherits AccionDeJuego{
    var tiempo = 30

    method initialize(){
        self.contarTiempo()
        director.suscribirEvento("tiempoTurnoHumano", 1000, {
            if (tiempo > 0) {
                tiempo -= 1
                self.contarTiempo()
            }
            else {
                director.desuscribirEvento("tiempoTurnoHumano") 
                gestorDeAcciones.perderTurno()
            }
        })
    }

    var ultimaCartaInspeccionada = 0
    var puedeUsarCarta = false // Flag que decide si se puede utilizar usarCarta() o no, para evitar usar una carta que no fue inspeccionada previamente.

    override method presionoUno(){
        ultimaCartaInspeccionada = 0
        puedeUsarCarta = true
        gestorDeAcciones.observarCarta(0)
    }

    override method presionoDos(){
        ultimaCartaInspeccionada = 1
        puedeUsarCarta = true
        gestorDeAcciones.observarCarta(1)
    }

    override method presionoTres(){
        ultimaCartaInspeccionada = 2
        puedeUsarCarta = true
        gestorDeAcciones.observarCarta(2)
    }

    override method presionoEnter(){
        if(puedeUsarCarta){
            gestorDeAcciones.usarCarta(ultimaCartaInspeccionada)
            director.desuscribirEvento("tiempoTurnoHumano")
        }
    }

    override method presionoC(){
        gestorDeAcciones.cancelarInspeccion()
        puedeUsarCarta = false
    }

    method contarTiempo(){
        director.mostrarEvento("Presioná una tecla (<1>, <2> o <3>) para examinar la carta y luego <Enter> para usarla.\nTe quedan " + tiempo + " segundos.")
    }
}

class AccionElegirCartaIA inherits AccionDeJuego{
    method initialize(){
        director.agendarEvento(2000, { gestorDeAcciones.usarCarta((0..2).anyOne())}) //a los 2 segundos, elige un nro aleatorio entre 0 y 2 y se lo pasa a gestorAcciones como parametro en usarCarta()
    }
}

class AccionEsperarLectura inherits AccionDeJuego{
    override method presionoEnter(){ // Espera a que el jugador presione Enter para continuar
        gestorDeAcciones.lecturaFinalizada()
    }
}