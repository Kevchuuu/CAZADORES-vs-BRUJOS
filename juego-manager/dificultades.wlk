object dificultadFacil {
    const property dadoPonderado = [ 1, 1, 1, 2, 2, 2, 2, 3, 3, 4, 5 ] // mas chances de sacar 1, 2 o 3 que el resto de numeros
    const property vidaInicial = 30
}

object dificultadNormal {
    const property dadoPonderado = [ 1, 2, 3, 4, 5, 6 ] // dado normal
    const property vidaInicial = 30
}

object dificultadDificil {
    const property dadoPonderado = [ 1, 2, 2, 3, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 6, 6, 6 ] // altas chances de sacar de un 3 en adelante
    const property vidaInicial = 30
}