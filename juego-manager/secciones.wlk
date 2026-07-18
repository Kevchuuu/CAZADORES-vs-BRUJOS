import elementos-del-juego.pantallasDeFinal.*
import juego-manager.fasesDeJuego.*
import elementos-del-juego.slots.*
import juego-manager.jugador.*
import juego-manager.gestoresDeAcciones.*
import dificultades.*
import elementos-del-juego.personajes.*
import fondos.*

// Las secciones manejan el flujo del juego y los input del jugador. Referido a la UI
class Seccion {
    const director

    //Decide que hacer en base a la tecla presionada
    method presionoUno(){}
    method presionoDos(){}
    method presionoTres(){}
    method presionoDerecha(){}
    method presionoIzquierda(){}
    method presionoM(){}
    method presionoEnter(){}
    method presionoC(){}
}

class SeccionMenuPrincipal inherits Seccion{
    method initialize(){
        director.cambiarFondo("fondoMenu.png")
        director.agendarEvento(500, {director.ponerMusicaDeFondo("musica_menu.mp3")})
    }

    override method presionoEnter(){
        director.reproducirSonidoAceptar()
        director.irASeleccionDeDificultad()
    }
}

class SeccionSeleccionPersonaje inherits Seccion {
    var seleccion = 0
    const personajesDisponibles = registroPersonajes.todos()
    const dificultad

    method initialize(){
        self.actualizarFondo() // Al inicializar define el fondo de pantalla
    }

    override method presionoDerecha(){
        /*  Avanzamos el índice en + 1. El '%' (módulo) calcularía el resto de la división.
            Con esto haríamos que la lista sea "circular" jeje: si estamos en el último personaje (índice 5 Geralt), 
            (5 + 1) % 6 nos devuelve 0 (volviendo al índice principal), por lo que estaríamos volviendo automáticamente al primer personaje. */
        seleccion = (seleccion + 1) % personajesDisponibles.size()
        director.reproducirSonidoTecla()
        self.actualizarFondo()
    }
    override method presionoIzquierda(){
        seleccion = (seleccion - 1 + personajesDisponibles.size()) % personajesDisponibles.size()
        director.reproducirSonidoTecla()
        self.actualizarFondo()
    }
    override method presionoEnter(){
        /* Al presionar ENTER, se devuelve el personaje seleccionado y uno al azar para la IA */
        const personaje1 = personajesDisponibles.get(seleccion)
        const personaje2 = personaje1.set().setRival().personajes().anyOne()

        const j1 = new Jugador(vidaInicial = dificultad.vidaInicial(), slots = slotsJugador1, personaje = personaje1, gestorDeAcciones = new GestorDeAccionesHumano(director = director), pantallaFinal = pantallaDeVictoria) //j1 representa al jugador humano. Su personaje se define en base a la selección.
        const j2 = new Jugador(vidaInicial = 30, slots = slotsJugador2, personaje = personaje2, gestorDeAcciones = new GestorDeAccionesIA(director = director), pantallaFinal = pantallaDeDerrota) //j2 representa al jugador que controla la IA. Su personaje se toma aleatoriamente del set rival del jugador humano.

        j1.contrincante(j2)
        j2.contrincante(j1)

        director.reproducirSonidoAceptar()
        director.configurarJugadores(j1, j2) // Le pasa al directorDePartida los jugadores seleccionados.
    }

    method actualizarFondo(){
        director.cambiarFondo("fondoSP_" + (seleccion + 1) + ".png")
    }
}

class SeccionSeleccionDificultad inherits Seccion { //Lee las flechas izquierda y derecha de forma circular para elegir entre fácil, normal y difícil.
    const dificultades = [ dificultadFacil, dificultadNormal, dificultadDificil ]
    var seleccion = 1 // Por defecto está seleccionada la dificultad normal
    
    method initialize(){
        self.actualizarFondo() // Al inicializar define el fondo de pantalla
    }

    override method presionoDerecha(){
        director.reproducirSonidoTecla()
        seleccion = (seleccion + 1) % dificultades.size()

        self.actualizarFondo()
    }
    override method presionoIzquierda(){
        director.reproducirSonidoTecla()
        seleccion = (seleccion - 1 + dificultades.size()) % dificultades.size()

        self.actualizarFondo()
    }

    override method presionoEnter(){
        director.reproducirSonidoAceptar()
        director.elegirDificultad(dificultades.get(seleccion))
    }

    method actualizarFondo(){
        director.cambiarFondo("fondoSD_" + (seleccion + 1) + ".png")
    }
}

class SeccionPartida inherits Seccion { // Tiene Fases de Juego. Estas fases son las encargadas de manejar el flujo de la partida una vez iniciada.
    const property jugador1
    const property jugador2
    const property dado
    var faseDeJuego = null
    var turnoActual

    method initialize(){
        director.cambiarFondo("tablero.png")
        director.ponerMusicaDeFondo(jugador1.personaje().set().musicaDeFondo())
        director.mostrarNarrador()
        jugador1.hacerVisible() // se dibujan los personajes en pantalla (la fotito de perfil)
        jugador2.hacerVisible() // idem
        jugador1.gestorDeAcciones().ligarAGestorPartida(self) // Se pasa a si mismo a los gestores de acciones para que puedan enviar mensajes para notificar eventos y poder seguir con el flujo del juego
        jugador2.gestorDeAcciones().ligarAGestorPartida(self)
        turnoActual = jugador1 // jugador 1 inicia el turno
        self.iniciarFaseDeRobo() // arranca la fase de robo del jugador 1 y de ahi en adelante continua el juego hasta que algun jugador se quede sin vida
    }

    /*
        El accionar ante las pulsaciones de teclas se delega a la acción actual que se encuentra referenciada en el gestor de acciones
        del jugador del cual es el turno.
        Por ejemplo, en la fase de seleccion de carta del jugador 1, las pulsaciones de teclas se van a enviar a la accion
        AccionElegirCartaHumano dentro de GestionDeAccionesHumano referenciado en jugador1
    */
    override method presionoUno(){ turnoActual.gestorDeAcciones().accionActual().presionoUno() }
    override method presionoDos(){ turnoActual.gestorDeAcciones().accionActual().presionoDos() }
    override method presionoTres(){ turnoActual.gestorDeAcciones().accionActual().presionoTres() }
    override method presionoM(){ turnoActual.gestorDeAcciones().accionActual().presionoM() }
    override method presionoEnter(){ turnoActual.gestorDeAcciones().accionActual().presionoEnter() }
    override method presionoC(){ turnoActual.gestorDeAcciones().accionActual().presionoC() }

    method iniciarFaseDeRobo(){
        faseDeJuego = new FaseRobo(director = director, gestorPartida = self, turnoActual = turnoActual)
    }

    method seRobaronCartas(){
        self.iniciarFaseDeSeleccionDeCarta()
    }

    method iniciarFaseDeSeleccionDeCarta(){
        faseDeJuego = new FaseSeleccionCarta(director = director, gestorPartida = self, turnoActual = turnoActual)
    }

    method jugoCarta(carta){
        self.iniciarResolucionDeRonda(carta)
    }

    method pasarTurno(){
        self.evaluarContinuidad()
    }

    method iniciarResolucionDeRonda(cartaJugada){
        faseDeJuego = new FaseResolucion(cartaJugada = cartaJugada, dado = dado, director = director, gestorPartida = self, turnoActual = turnoActual)
    }

    method lecturaFinalizada(){
        director.mostrarEvento("")
        self.evaluarContinuidad()
    }

    method evaluarContinuidad(){
        faseDeJuego = new FaseEvaluarContinuidad(jugador1 = jugador1, jugador2 = jugador2, director = director, gestorPartida = self, turnoActual = turnoActual)
    }

    method siguienteRonda(){
        turnoActual = turnoActual.contrincante()
        self.iniciarFaseDeRobo()
    }

    method gano(jugador){
        director.finDelJuego(jugador)
    }
}

class SeccionFinDelJuego inherits Seccion{
    const ganador

    method initialize(){
        const pantallaFinal = new Fondo(imagen = ganador.pantallaFinal().imagenDeFondo())
        pantallaFinal.agregarALaPantalla()
        pantallaFinal.reproducirSonido(ganador.pantallaFinal().sonido(), 0.7)
    }

    override method presionoEnter(){
        director.limpiarPantalla()
        director.iniciarJuego()
    }
}