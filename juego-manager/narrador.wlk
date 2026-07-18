import visual.*

object narrador inherits Visual { //Se encarga de mostrar los efectos de las cartas en cada turno
    method decir(mensaje){
        game.say(self, mensaje)
    }

    method callar(){
        game.say(self, null)
    }

    override method image() = "narrador.png" // falta la imagen del narrador, que es un personaje que va a estar en la pantalla y va a decir los efectos de las cartas
    override method position() = game.origin()
}