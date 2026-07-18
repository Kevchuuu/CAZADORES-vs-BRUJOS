import wollok.game.game.*

class Visual{
    var property position = game.origin()
    var property imagen = ""

    method image() = imagen
    
    method agregarALaPantalla(){
        if (!game.hasVisual(self)){
            game.addVisual(self)
        }
    }
    
    method quitarDeLaPantalla(){
        if (game.hasVisual(self)){
            game.removeVisual(self)
        }
    }

    method agendarEvento(tiempo, unEvento){
        game.schedule(tiempo, unEvento)
    }

    method reproducirSonido(archivo, volumen){
        const sonido = game.sound(archivo)
        sonido.volume(volumen)
        sonido.play()
    }

}