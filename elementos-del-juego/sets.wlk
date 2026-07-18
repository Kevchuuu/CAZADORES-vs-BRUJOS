import cartas.*
import personajes.*

// Archivo para definicion de assets y mazos para cada clase específica (Brujo o Cazador)

object setBrujo{
    const property personajes = registroPersonajes.brujos()
    const property baraja = [ hechizoDeDebilitacion, maldicionDuplicadora, ondaDeChoqueMistica, pactoDemoniaco, 
    proyectilDeEnergia, rayoInestable, ritualOscuro, tormentaDelCaos, trampaIlusoria, transfusionDeVida, furiaAncestral, lanzaDeCristal,
    esenciaVital, eclipseArcano, runaExplosiva ]
    const property imagenDorsoCarta = "dorso-brujos.png"
    const property musicaDeFondo = "witch-blood.mp3"

    method setRival() = setCazador //devuelve el set rival. Esto sirve inicialmente en la seleccion de personajes
}

object setCazador{
    const property personajes = registroPersonajes.cazadores()
    const property baraja = [ataqueCoordinado, cuchilloArrojadizo, disparoALaCabeza, escudoDeAleacion, espadazoDeHierro, granadaAlquimista,
    inyeccionDeAdrenalina, municionDePuntaHueca, trampaDeOso, redDeContencion, pernoDeBallesta, municionDePlata, elixirAntidoto, disparoSobrecarga ]
    const property imagenDorsoCarta = "dorso-cazadores.png" 
    const property musicaDeFondo = "lets-go-hunt.mp3" 

    method setRival() = setBrujo
}