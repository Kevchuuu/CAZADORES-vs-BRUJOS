import visual.*

class MazoBase inherits Visual {
    const cartas = []
    const slots
}
class Mazo inherits MazoBase { // Esto está verde, pero básicamente mazo ahora es una clase aparte que se autogestiona y se muestra en pantalla.
    const set
	var cementerio

    method initialize(){
        cementerio = new Cementerio(slots = slots)
        cartas.addAll(set.baraja())
        cartas.randomize()
    }

    method pispiarCartas(cant){
        if(cartas.size() < cant){
            self.recuperarDelCementerio()
        }
        return cartas.take(cant)
    }

    method devolverAlMazo(unaLista){
        cartas.addAll(unaLista)
    }

    method mandarAlCementerio(unaLista){
        cementerio.mandarCartas(unaLista)
    }

    method mandarCartaAlCementerio(unaCarta){
        cementerio.mandarCarta(unaCarta)
    }

    method robarCartas(unaLista){
        cartas.removeAll(unaLista)
    }

    method recuperarDelCementerio(){
        const cartasARecuperar = cementerio.cartasEnCementerio().randomize()
        cartas.addAll(cartasARecuperar)
        cementerio.sacarTodas()
    }

    method agregarCementerioAPantalla(){
        cementerio.agregarALaPantalla()
    }

    override method position() = slots.slotMazo()

    override method image() = if (!cartas.isEmpty()) set.imagenDorsoCarta() else ""
}

class Cementerio inherits MazoBase {
    method cartasEnCementerio() = cartas
    method sacarTodas(){
        cartas.clear()
    }

    method mandarCartas(unaLista){
        cartas.addAll(unaLista)
    }

    method mandarCarta(unaCarta){
        cartas.add(unaCarta)
    }

    override method image() = if(!cartas.isEmpty()) cartas.last().imagenFrente() else null

    override method position() = slots.slotCementerio()
}