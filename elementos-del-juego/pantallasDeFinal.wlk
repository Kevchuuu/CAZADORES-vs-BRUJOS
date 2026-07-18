// Se definen 2 objetos pantalla que van a estar referenciados desde los jugadores. De esta forma, al ganar alguno se muestra una pantalla u otra

object pantallaDeVictoria{
    method imagenDeFondo() = "victoria.png"
    method sonido() = "victory.mp3"
}

object pantallaDeDerrota{
    method imagenDeFondo() = "derrota.png"
    method sonido() = "gameover.mp3"
}
