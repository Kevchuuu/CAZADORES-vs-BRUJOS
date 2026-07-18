// Este archivo define la clase modificadorDeDanio


class ModificadorDeDanio{
    var duracion
    const modificador
    var contenedor = null

    method contenedor(unContenedor){
        contenedor = unContenedor
    }

    method aplicarModificador(danioOriginal)
    {
        if (duracion > 0){
            duracion -= 1
            return modificador.apply(danioOriginal)
        }
        else{
            contenedor.remove(self)
            return danioOriginal
        }

    }
}