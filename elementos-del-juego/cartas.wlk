import elementos-del-juego.sets.*
import elementos-del-juego.modificadorDeDanio.ModificadorDeDanio
import visual.*
import juego-manager.jugador.*
import juego-manager.secciones.*
import juego-manager.directorDeJuego.*
import elementos-del-juego.dado.*

class Carta inherits Visual{
    var pos = game.at(0, 0)
    method descripcion()
    method imagenFrente()
    method imagenDorso()
    method imagenGrande()
    method nombre()
    method requiereDado()

    method aplicarEfecto(valorDado, usuario, rival, director) // Métodos abstractos a implementar por cada carta
    method confeccionarNarracion(jugador, rival, puntosDanio)

    method mostrarBocaAbajoEnSlot(posicion){ 
        self.mostrarCarta(posicion, self.imagenDorso())
    }

    method mostrarCarta(posicion, img){
        pos = posicion
        imagen = img
        self.agregarALaPantalla()
    }

    override method position() = pos

    method cambiarPos(nuevaPos){
        pos = nuevaPos
    }

    method aplicarModificadoresDeDanio(danioOriginal, coleccionDeModificadores){
        return coleccionDeModificadores.fold(danioOriginal, { danioFinal, modificador => modificador.aplicarModificador(danioFinal)}).max(0)
        // Básicamente aplica cada modificador al daño original paso a paso. Es decir, aplica el primer modificador y al resultado le aplica el segundo modificador y asi
    }
}

class CartaCazador inherits Carta {
    override method imagenDorso() = setCazador.imagenDorsoCarta()
}

class CartaBrujo inherits Carta {
    override method imagenDorso() = setBrujo.imagenDorsoCarta()
}



//  CARTAS DE BRUJO


object hechizoDeDebilitacion inherits CartaBrujo {
    override method nombre() = "Hechizo de debilitación"
     override method imagenGrande() = "hechizo-debilitacion-grande.png"
    override method imagenFrente() = "hechizo-debilitacion.png"
    override method descripcion() = "Inflige la mitad del daño del dado (redondeado hacia arriba). El rival deberá restar 2 puntos a su tirada en su próximo turno."
    override method requiereDado() = true

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = (valorDado / 2).roundUp()
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)
        rival.agregarModificadorDeDanio(new ModificadorDeDanio(duracion = 1, modificador = { d => (d - 2).max(0) }))

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " lanzó Hechizo de Debilitación reduciendo " + puntosDanio + " de vida a " + rival.nombre() + " y debilitando su próximo ataque."
    }
}

object maldicionDuplicadora inherits CartaBrujo {
    override method nombre() = "Maldición duplicadora"
    override method imagenGrande() = "maldicion-duplicadora-grande.png"
    override method imagenFrente() = "maldicion-duplicadora.png"
    override method descripcion() = "Duplica el resultado del dado y lo aplica como daño directo."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado * 2
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " desató una Maldición Duplicadora causando un brutal impacto de " + puntosDanio + " de daño a " + rival.nombre() + "."
    }
}

object ondaDeChoqueMistica inherits CartaBrujo {
    override method nombre() = "Onda de choque mística"
    override method imagenGrande() = "onda-choque-mistica-grande.png"
    override method imagenFrente() = "onda-choque-mistica.png"
    override method descripcion() = "Inflige daño igual al dado y obliga al rival a descartar una carta de su mano."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)
        rival.descartarAleatoriamente()

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " usó Onda de Choque Mística: causó " + puntosDanio + " de daño e hizo que " + rival.nombre() + " descarte una carta."
    }
}

object pactoDemoniaco inherits CartaBrujo {
    override method nombre() = "Pacto Demoníaco"
    override method imagenGrande() = "pacto-demoniaco-grande.png"
    override method imagenFrente() = "pacto-demoniaco.png"
    override method descripcion() = "Duplica el resultado del dado como daño al enemigo, a costa de sacrificar 2 puntos de tu propia vida."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado * 2
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)
        jugador.recibirDanio(2)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " selló un Pacto Demoniaco: dañó por " + puntosDanio + " a " + rival.nombre() + " pero sacrificó 2 puntos de vida."
    }
}

object proyectilDeEnergia inherits CartaBrujo {
    override method nombre() = "Proyectil de Energía"
    override method imagenGrande() = "proyectil-energia-grande.png"
    override method imagenFrente() = "proyectil-energia.png"
    override method descripcion() = "Inflige daño directo equivalente al valor del dado."
    override method requiereDado() = true

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())

        rival.recibirDanio(danioFinal)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " canalizó un Proyectil de Energía impactando por " + puntosDanio + " a " + rival.nombre() + "."
    }
}

object rayoInestable inherits CartaBrujo {
    override method nombre() = "Rayo Inestable"
    override method imagenGrande() = "rayo-inestable-grande.png"
    override method imagenFrente() = "rayo-inestable.png"
    override method descripcion() = "Tira el dado: si es par, dado + 4 de daño. Si es impar, dado - 2 de daño."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = if (valorDado.even()) valorDado + 4 else (valorDado - 2).max(0)
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return "¡El Rayo Inestable de " + jugador.nombre() + " se desató! Causó " + puntosDanio + " de daño a " + rival.nombre() + "."
    }
}

object ritualOscuro inherits CartaBrujo {
    override method nombre() = "Rayo inestable"
    override method imagenGrande() = "ritual-oscuro-grande.png"
    override method imagenFrente() = "ritual-oscuro.png"
    override method descripcion() = "Inflige daño equivalente al dado más 3 puntos adicionales."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado + 3
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        
        rival.recibirDanio(danioFinal)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " completó un Ritual Oscuro e infligió " + puntosDanio + " de daño a " + rival.nombre() + "."
    }
}

object tormentaDelCaos inherits CartaBrujo {
    override method nombre() = "Tormenta del caos"
    override method imagenGrande() = "tormenta-caos-grande.png"
    override method imagenFrente() = "tormenta-caos.png"
    override method descripcion() = "No requiere dado. Inflige 6 puntos de daño de forma automática."
    override method requiereDado() = false
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioFinal = self.aplicarModificadoresDeDanio(6, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return "¡Una Tormenta del Caos azota el campo! " + rival.nombre() + " sufre " + puntosDanio + " de daño automático."
    }
}

object trampaIlusoria inherits CartaBrujo {
    override method nombre() = "Trampa ilusoria"
    override method imagenGrande() = "trampa-ilusoria-grande.png"
    override method imagenFrente() = "trampa-ilusoria.png"
    override method descripcion() = "No inflige daño. El cazador pierde la fase de ataque en su próximo turno."
    override method requiereDado() = false
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        rival.perderTurnos(1)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, 0))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " conjuró una Trampa Ilusoria: " + rival.nombre() + " se ha confundido y perderá su próxima fase de ataque."
    }
}

object transfusionDeVida inherits CartaBrujo {
    override method nombre() = "Transfusión de vida"
    override method imagenGrande() = "transfusion-vida-grande.png"
    override method imagenFrente() = "transfusion-vida.png"
    override method descripcion() = "Inflige daño igual al dado y restaura tu vida la mitad de ese valor."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        const cura = (danioFinal / 2).roundUp()
        
        rival.recibirDanio(danioFinal)
        jugador.curar(cura)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        const puntosCura = (puntosDanio / 2).roundUp()
        return jugador.nombre() + " usó Transfusión de Vida: drenó " + puntosDanio + " de salud a " + rival.nombre() + " y se curó " + puntosCura + " puntos."
    }
}



// 13. Furia Ancestral
object furiaAncestral inherits CartaBrujo {
    override method nombre() = "Furia Ancestral"
    override method imagenGrande() = "furia-ancestral-grande.png"
    override method imagenFrente() = "furia-ancestral.png"
    override method descripcion() = "Hace dado + 2 de daño. Si el resultado total supera 7, tu brujo pierde 1 punto de vida por el esfuerzo."
    override method requiereDado() = true

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado + 2
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)
        if (danioFinal > 7) {
            jugador.recibirDanio(1)
        }
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Furia ancestral: se redujo en " + puntosDado + " la vida de " + rival.nombre() + "."
    }
}

// 14. Lanza de Cristal
object lanzaDeCristal inherits CartaBrujo {
    override method nombre() = "Lanza de Cristal"
    override method imagenGrande() = "lanza-cristal-grande.png"
    override method imagenFrente() = "lanza-cristal.png"
    override method descripcion() = "Inflige daño igual al dado +1. Si el dado es 6, hace 3 puntos de daño extra."
    override method requiereDado() = true

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioExtra = if (valorDado == 6) 3 else 0
        const danioInicial = valorDado + 1
        const valor = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        const danioFinal = valor + danioExtra
        rival.recibirDanio(valor)
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Lanza de cristal: se redujo en " + puntosDado + " la vida de " + rival.nombre() + "."
    }
}

// 15. Esencia Vital
object esenciaVital inherits CartaBrujo {
    override method nombre() = "Esencia Vital"
    override method imagenGrande() = "esencia-vital-grande.png"
    override method imagenFrente() = "esencia-vital.png"
    override method descripcion() = "No hace daño. Recuperás 5 puntos de vida."
    override method requiereDado() = false

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        jugador.curar(5)
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, 0))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Esencia vital: se curó 5 puntos de vida."
    }
}

// 16. Eclipse Arcano
object eclipseArcano inherits CartaBrujo {
    override method nombre() = "Eclipse Arcano"
    override method imagenGrande() = "eclipse-arcano-grande.png"
    override method imagenFrente() = "eclipse-arcano.png"
    override method descripcion() = "Si el dado sale 4, 5 o 6, hace 8 de daño fijo. Si sale 1, 2 o 3, hace 3 de daño fijo."
    override method requiereDado() = true

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = if (valorDado >= 4) 8 else 3
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Eclipse arcano: se redujo en " + puntosDado + " la vida de " + rival.nombre() + "."
    }
}


// 19. Runa Explosiva
object runaExplosiva inherits CartaBrujo {
    override method nombre() = "Runa Explosiva"
    override method imagenGrande() = "runa-explosiva-grande.png"
    override method imagenFrente() = "runa-explosiva.png"
    override method descripcion() = "Ignora el dado. Hace 5 de daño fijo. Tu brujo recibe 1 de daño por el esfuerzo mágico."
    override method requiereDado() = false

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioFinal = self.aplicarModificadoresDeDanio(5, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)
        jugador.recibirDanio(1)
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, 5))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Runa explosiva: se redujo en " + puntosDado + " la vida de " + rival.nombre() + "."
    }
}



 // CARTAS DE CAZADOR


object ataqueCoordinado inherits CartaCazador {
    override method nombre() = "Ataque coordinado"
    override method imagenGrande() = "ataque-coordinado-grande.png"
    override method imagenFrente() = "ataque-coordinado.png"
    override method descripcion() = "Inflige el doble del dado si tienes más vida que el rival; de lo contrario, daño igual al dado."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = if (jugador.vida() > rival.vida()) valorDado * 2 else valorDado
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " ejecutó un Ataque Coordinado causando " + puntosDanio + " de daño a " + rival.nombre() + "."
    }
}

object cuchilloArrojadizo inherits CartaCazador {
    override method nombre() = "Cuchillo arrojadizo"
    override method imagenGrande() = "cuchillo-arrojadizo-grande.png"
    override method imagenFrente() = "cuchillo-arrojadizo.png"
    override method descripcion() = "Inflige daño equivalente al valor del dado."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)

        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " lanzó un Cuchillo Arrojadizo infligiendo " + puntosDanio + " de daño a " + rival.nombre() + "."
    }
}

object disparoALaCabeza inherits CartaCazador {
    override method nombre() = "Disparo a la cabeza"
    override method imagenGrande() = "disparo-cabeza-grande.png"
    override method imagenFrente() = "disparo-cabeza.png"
    override method descripcion() = "Si el dado es 4, 5, 6, el daño se duplica. Si es 1, 2, 3, el ataque falla."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = if (valorDado >= 4) valorDado * 2 else 0
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        
        if (danioFinal > 0) {
            rival.recibirDanio(danioFinal)
        }
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        if (puntosDanio > 0) {
            return "¡DISPARO EN LA CABEZA! " + jugador.nombre() + " acertó un tiro letal de " + puntosDanio + " de daño a " + rival.nombre() + "."
        } else {
            return jugador.nombre() + " intentó un Disparo a la Cabeza pero erró el tiro catastróficamente."
        }
    }
}

object escudoDeAleacion inherits CartaCazador {
    override method nombre() = "Escudo de aleacion"
    override method imagenGrande() = "escudo-aleacion-grande.png"
    override method imagenFrente() = "escudo-aleacion.png"
    override method descripcion() = "Inflige la mitad del daño del dado y el brujo rival pierde un turno."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = (valorDado / 2).roundUp()
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        
        rival.recibirDanio(danioFinal)
        rival.perderTurnos(1)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " golpeó con su Escudo de Aleación (" + puntosDanio + " daño) y aturdió a " + rival.nombre() + ", cancelando su ataque."
    }
}

object espadazoDeHierro inherits CartaCazador {
    override method nombre() = "Espadazo de hierro"
    override method imagenGrande() = "espadazo-grande.png"
    override method imagenFrente() = "espadazo.png"
    override method descripcion() = "Esta carta no tiene efecto extra, solo inflige daño según el valor del dado."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " atacó con un firme Espadazo de Hierro restando " + puntosDanio + " de vida a " + rival.nombre() + "."
    }
}

object granadaAlquimista inherits CartaCazador {
    override method nombre() = "Granada alquimista"
    override method imagenGrande() = "granada-alquimista-grande.png"
    override method imagenFrente() = "granda-alquimista.png"
    override method descripcion() = "Inflige daño igual al valor del dado más 4."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado + 4
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        
        rival.recibirDanio(danioFinal)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return "¡BUM! La Granada Alquimista de " + jugador.nombre() + " explotó causándole " + puntosDanio + " de daño a " + rival.nombre() + "."
    }
}

object inyeccionDeAdrenalina inherits CartaCazador {
    override method nombre() = "Inyección de adrenalina"
    override method imagenGrande() = "inyeccion-adrenalina-grande.png"
    override method imagenFrente() = "inyeccion-adenalina.png"
    override method descripcion() = "Esta carta no inflige daño, pero recuperas vida según el valor del dado multiplicado por 2."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const cura = valorDado * 2
        
        jugador.curar(cura)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, cura))
    }

    override method confeccionarNarracion(jugador, rival, puntosCura) {
        return jugador.nombre() + " se aplicó una Inyección de Adrenalina y logró recuperar " + puntosCura + " puntos de vida."
    }
}   

object municionDePuntaHueca inherits CartaCazador {
    override method nombre() = "Munición de punta hueca"
    override method imagenGrande() = "municion-hueca-grande.png"
    override method imagenFrente() = "municion-hueca.png"
    override method descripcion() = "Inflige daño igual al valor del dado más 2."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado + 2
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        
        rival.recibirDanio(danioFinal)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " disparó Munición de Punta Hueca haciendo " + puntosDanio + " de daño a " + rival.nombre() + "."
    }
}

object trampaDeOso inherits CartaCazador {
    override method nombre() = "Trampa de oso"
    override method imagenGrande() = "trampa-oso-grande.png"
    override method imagenFrente() = "trampa-oso.png"
    override method descripcion() = "Infliges dado - 1 de daño (mínimo 0) y el brujo rival no podrá utilizar ninguna carta el próximo turno."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = (valorDado - 1).max(0)
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        
        rival.recibirDanio(danioFinal)
        rival.perderTurnos(1)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDanio) {
        return jugador.nombre() + " atrapó a " + rival.nombre() + " en una Trampa de Oso (" + puntosDanio + " daño) impidiéndole usar cartas en su próximo turno."
    }
}

// 11. Red de Contención (Adaptada: Daña y hace perder fase de ataque en lugar de debilitar)
object redDeContencion inherits CartaCazador {
    override method nombre() = "Red de contención"
    override method imagenGrande() = "red-contencion-grande.png"
    override method imagenFrente() = "red-contencion.png"
    override method descripcion() = "Inflige daño igual al dado y obliga al rival a perder su próxima fase de ataque."
    override method requiereDado() = true
    
    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        rival.recibirDanio(danioFinal)
        rival.perderTurnos(1)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Red de contención: atrapó a " + rival.nombre() + " causándole " + puntosDado + " de daño y haciéndole perder su fase de ataque."
    }
}

// 12. Perno de Ballesta Pesado (Adaptada: Removida la debilitación y el descarte de cartas)
object pernoDeBallesta inherits CartaCazador {
    override method nombre() = "Perno de ballesta"
    override method imagenGrande() = "perno-ballesta-grande.png"
    override method imagenFrente() = "perno-ballesta.png"
    override method descripcion() = "Inflige daño igual al dado + 2."
    override method requiereDado() = true

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado + 2
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        
        rival.recibirDanio(danioFinal)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Perno de ballesta causando " + puntosDado + " de daño a " + rival.nombre() + "."
    }
}

// 13. Munición de Plata (Adaptada: Removida la debilitación, mantiene la bonificación por dado impar)
object municionDePlata inherits CartaCazador {
    override method nombre() = "Munición de plata"
    override method imagenGrande() = "munición-plata-grande.png"
    override method imagenFrente() = "municion-plata.png"
    override method descripcion() = "Si el dado es impar, suma +3 de daño extra por quemadura de plata."
    override method requiereDado() = true

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioExtra = if (!valorDado.even()) 3 else 0
        const danio = self.aplicarModificadoresDeDanio(valorDado, jugador.modificadoresDeDanio())
        const danioFinal = danio + danioExtra
        
        rival.recibirDanio(danioFinal)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Munición de Plata: se redujo en " + puntosDado + " la vida de " + rival.nombre() + "."
    }
}

// 14. Elixir Antídoto (Se mantiene idéntica ya que es puramente curación)
object elixirAntidoto inherits CartaCazador {
    override method nombre() = "Elixir antídoto"
    override method imagenGrande() = "elixir-antidoto-grande.png"
    override method imagenFrente() = "elixir-antidoto.png"
    override method descripcion() = "No hace daño. Te cura 4 de vida fijos."
    override method requiereDado() = false

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        jugador.curar(4)
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, 4))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " bebió un Elixir antídoto y recuperó " + puntosDado + " puntos de vida."
    }
}

object disparoSobrecarga inherits CartaCazador {
    override method nombre() = "Disparo de sobrecarga"
    override method imagenGrande() = "disparo-sobrecarga-grande.png"
    override method imagenFrente() = "disparo-sobrecarga.png"
    override method descripcion() = "Inflige el doble del dado, pero te autoinfligís 3 de daño por el retroceso."
    override method requiereDado() = true

    override method aplicarEfecto(valorDado, jugador, rival, director) {
        const danioInicial = valorDado * 2
        const danioFinal = self.aplicarModificadoresDeDanio(danioInicial, jugador.modificadoresDeDanio())
        
        rival.recibirDanio(danioFinal)
        jugador.recibirDanio(3)
        
        director.narrarEfectos(self.confeccionarNarracion(jugador, rival, danioFinal))
    }

    override method confeccionarNarracion(jugador, rival, puntosDado) {
        return jugador.nombre() + " usó Disparo de sobrecarga: causó " + puntosDado + " de daño a " + rival.nombre() + " pero el retroceso le costó 3 de vida."
    }
}