import elementos-del-juego.barraDeVida.*
import juego-manager.mazo.*
import visual.*

class Jugador inherits Visual {
	const vidaInicial // se pasa por parametro al instanciar
    const slots // se pasa por parametro al instanciar
    const property personaje // se pasa por parametro al instanciar
	const property gestorDeAcciones // se pasa por parametro al instanciar. Gestiona los movimientos. Decide polimórficamente el comportamiento de un jugador humano o un jugador IA
	var property contrincante = null // almacena al contrincante. Arranca en null, pero al terminar de instanciar a ambos jugadores, se definen los contrincantes entre sí.
	const property pantallaFinal // referencia a la pantalla final que se mostrara si el jugador gana la partida.
	
    var mazo // se instancia en initialize
    var barraDeVida // se instancia en initialize
    
	const cartasMano = []

    method initialize(){
        mazo = new Mazo(set = personaje.set(), slots = slots)
        barraDeVida = new BarraDeVida(vida = vidaInicial, slots = slots)
		gestorDeAcciones.ligarAJugador(self) // se pasa a si mismo al gestorDeAcciones para que el mismo tenga control sobre el jugador.
    }

	method nombre() = personaje.nombre()

	method cartasEnMano() = cartasMano

	method estaVivo() = barraDeVida.estaVivo()
    
	method vida() = barraDeVida.vida()

	method presentacion() = personaje.presentacion()

	//------------------EFECTOS DE CARTAS---------------------------

	const property modificadoresDeDanio = []

	var turnosPerdidos = 0

	method agregarModificadorDeDanio(modificador){
		modificador.contenedor(modificadoresDeDanio) // Le paso la colección para que al acabarse la duración de un modificador de danio se saque automáticamente de la colección
		modificadoresDeDanio.add(modificador)
	}

	method recibirDanio(cantidad) {
		barraDeVida.restarVida(cantidad)
	}

	method curar(cantidad) {
		barraDeVida.curarVida(cantidad)
	}

	method perderTurnos(cantidad){
		turnosPerdidos += cantidad
	}

	method puedeJugar() = turnosPerdidos == 0

	method restarTurnoPerdido(){
		turnosPerdidos = (turnosPerdidos - 1).max(0)
	}

	//--------------------------------------------------------------

	method robarCartas() {
		const cant = (3 - cartasMano.size()).max(0)
        const cartasARobar = mazo.pispiarCartas(cant)
        self.agregarCartasALaManoConEfecto(cartasARobar)
        mazo.robarCartas(cartasARobar)
	}

	method agregarCartasALaManoConEfecto(cartasARobar){
		var index = 0
		var tiempoPorCarta = 500 // en ms

		cartasARobar.forEach({
			c => 
				self.agendarEvento(tiempoPorCarta * index, {
					cartasMano.add(c)
					const pos = slots.slotsCartas().get(cartasMano.size() - 1)
					gestorDeAcciones.accionAlAgarrarCarta(c, pos)
					console.println(c.nombre() + pos) // Para debug
					self.reproducirSonido("sonido-carta.mp3", 1)
				})
				index += 1
		}) // Hace efecto de agarrar carta de a una reproduciendo el sonido "sonido-carta.mp3"
	}

	method reordenarCartas(){
		var index = 0
		cartasMano.forEach({
			c => c.cambiarPos(slots.slotsCartas().get(index))
			index += 1
		})
	}

	method jugarCarta(carta) {
		cartasMano.remove(carta)
		carta.quitarDeLaPantalla()
		mazo.mandarCartaAlCementerio(carta)
	}

	method descartarAleatoriamente() {
		if (cartasMano.size() > 1) {
			const carta = cartasMano.anyOne()
			cartasMano.remove(carta)
			carta.quitarDeLaPantalla()
			mazo.mandarCartaAlCementerio(carta)
		}
	}

	method tamanioMazo() = mazo.cantidadDeCartas()

	override method position() = slots.slotImagen()

    override method image() = personaje.imagen()

	method hacerVisible(){
		self.agregarALaPantalla()
        mazo.agregarALaPantalla()
		mazo.agregarCementerioAPantalla()
        barraDeVida.agregarALaPantalla()
	}
}