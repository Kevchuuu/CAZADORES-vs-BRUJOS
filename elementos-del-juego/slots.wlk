// Este archivo simplemente define objetos con las ubicaciones de los slots del tablero que devuelven dicha posicion.

object slotsJugador1{
    method slotImagen() = game.at(49, 5)
    method slotBarraDeVida() = game.at(48, 1)
    method slotMazo() = game.at(48, 15)
    method slotCementerio() = game.at(39, 15)
    method slotsCartas() = [ game.at(15, 2), game.at(25, 2), game.at(35, 2) ]
    //                              1      ,        2      ,        3
}

object slotsJugador2{
    method slotImagen() = game.at(2, 35)
    method slotBarraDeVida() = game.at(3, 31)
    method slotMazo() = game.at(2, 18)
    method slotCementerio() = game.at(11, 18)
    method slotsCartas() = [ game.at(15, 31), game.at(25, 31), game.at(35, 31) ]
    //                              1      ,        2      ,        3
}

object slotDado{
    method pos() = game.at(27, 20)
}

object slotCartaInspeccion{
    method pos() = game.at(17, 8)
}