import elementos-del-juego.slots.*
import visual.*
import juego-manager.dificultades.*

class Dado inherits Visual { // Hereda de la clase Visual, con imagen inicializada en "dado.gif"
    override method position() = slotDado.pos()

    method mostrarCara(nro){
        imagen = "dadoC" + nro + ".png"
    }

    method dadoGirando(){
        imagen = "dado.gif"
    }

    method initialize(){
        self.dadoGirando() // Al instanciar el dado, automáticamente se pone su animación de giro
    }

    method tirarDado(carasPonderadas) { 
        // Devuelve un entero basado en la coleccion que entra como parámetro
        const valorActual = carasPonderadas.anyOne()
        self.animacionDado(valorActual)
        return valorActual
    }

    method animacionDado(caraFinal) {
        // Añade el dado girando a la pantalla, cambia a la cara del dado que corresponde y vuelve a settearlo para que en la prox invocación aparezca girando.
        self.reproducirSonidoDado()
        self.agregarALaPantalla()
        self.agendarEvento(2500, {
            self.mostrarCara(caraFinal) // A los 2.5s despues de que aparece girando, se cambia la imagen a la cara que salió.
            self.agendarEvento(2000, { // Se agenda un nuevo evento para que a los 2 segundos de haberse visto la cara desaparezca el dado
                self.quitarDeLaPantalla() // Se borra el dado de la pantalla
                self.dadoGirando() // Se vuelve a establecer su imagen en su animación girando.
            })
        })

        /*
            Esta animación si o si requiere que el directorDeJuego espere al dado para continuar con el juego. Sino, el juego continua mientras
            el dado está girando, lo cual le quita el sentido a la animación
        */
    }

    method reproducirSonidoDado(){
        self.reproducirSonido("dado-girando.mp3", 0.3)
    }
}