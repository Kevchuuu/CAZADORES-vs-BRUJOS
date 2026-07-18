import visual.*

//Clase que modela una barra de vida visible en el juego
class BarraDeVida inherits Visual{
    var vida
    const property slots

    method curarVida(cantidad){
        vida = (vida + cantidad).min(30)
    }

    method restarVida(cantidad){
        vida = (vida - cantidad).max(0)
    }

    method estaVivo() = vida > 0
    method estaMuerto() = vida <= 0

    method vida() = vida

    override method image() = "barra_de_vida" + vida + ".png"

    override method position() = slots.slotBarraDeVida()
}