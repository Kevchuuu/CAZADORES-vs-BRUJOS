import elementos-del-juego.slots.*
import fondos.*
import dificultades.*
import secciones.*
import narrador.*
import elementos-del-juego.dado.*
import elementos-del-juego.personajes.*
import elementos-del-juego.sets.*

object directorDeJuego {
    var property seccionActual = null //La seccion actual maneja el input y le dice que hacer al director. Arranca en null para que el control del flujo de secciones lo tome el método iniciarJuego()
    var property dificultad = null
    const fondo = new Fondo()
    var musicaDeFondo = game.sound("")

    var jugador1 = null //Almacena al jugador humano
    var jugador2 = null //Almacena al jugador controlado por la IA
    var dado = null

    const comunicador = narrador
    const volumenMusicaDeFondo = 0.4

    //Por el momento lo encaré de esta forma
    var property turnoActual = null // Almacenará el objeto de estado del turno actual

    method configurarJugadores(j1, j2){
        jugador1 = j1
        jugador2 = j2

        self.comenzarPartida()
    }

    method elegirDificultad(unaDificultad){
        dificultad = unaDificultad
        dado = new Dado()
        
        self.irASeleccionDePersonaje()
    }

    method mostrarEvento(texto){ //Recibe un texto (inicialmente lo envían las cartas al aplicar efecto) y se lo pasa al narrador para que lo muestre en pantalla
        comunicador.decir(texto)
    }

    method narrarEfectos(narracion){
        comunicador.decir(narracion + " Presioná <ENTER> para continuar.")
    }

    method mostrarNarrador(){
        comunicador.agregarALaPantalla()
    }

    method finDelJuego(ganador){ //SeccionPartida deberia utilizar este método para avisar que ganó algun jugador
        self.ponerMusicaDeFondo("")
        seccionActual = new SeccionFinDelJuego(ganador = ganador, director = self)
    }

    method iniciarJuego(){
        fondo.agregarALaPantalla()
        comunicador.quitarDeLaPantalla()
        seccionActual = new SeccionMenuPrincipal(director = self)
    }

    method irASeleccionDeDificultad(){
        seccionActual = new SeccionSeleccionDificultad(director = self)
    }

    method irASeleccionDePersonaje(){
        seccionActual = new SeccionSeleccionPersonaje(director = self, personajesDisponibles = registroPersonajes.todos(), dificultad = dificultad)
    }

    method comenzarPartida(){ // Cambia a la seccion de partida. Le pasa los jugadores y el dado. Se pone la imagen del tablero.
        seccionActual = new SeccionPartida(director = self, jugador1 = jugador1, jugador2 = jugador2, dado = dado)
    }

    method cambiarFondo(unFondo){
        fondo.imagen(unFondo)
    }

    method ponerMusicaDeFondo(unArchivo){
        if (musicaDeFondo.played()){ // Si esta reproduciendo, se detiene y libera los recursos
            musicaDeFondo.stop()
        }
        musicaDeFondo = game.sound(unArchivo) // Se carga el nuevo archivo
        musicaDeFondo.shouldLoop(true) // Se define para que loopee
        musicaDeFondo.volume(volumenMusicaDeFondo)
        musicaDeFondo.play() // Se inicia la reproducción
    }

    method reproducirSonido(archivo, volumen){
        const sonido = game.sound(archivo)
        sonido.volume(volumen)
        sonido.play()
    }

    method reproducirSonidoTecla(){
        self.reproducirSonido("sonidoTecla.mp3", 0.5)
    }

    method reproducirSonidoAceptar(){
        self.reproducirSonido("sonidoAceptar.mp3", 0.5)
    }

    method agendarEvento(tiempo, unEvento){
        game.schedule(tiempo, unEvento)
    }

    method suscribirEvento(unNombre, tiempo, unaAccion){
        game.onTick(tiempo, unNombre, unaAccion)
    }

    method desuscribirEvento(nombre){
        game.removeTickEvent(nombre)
    }

    method limpiarPantalla(){
        game.allVisuals().forEach({v => game.removeVisual(v)})
    }
}