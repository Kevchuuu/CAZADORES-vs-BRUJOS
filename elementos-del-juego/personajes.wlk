import elementos-del-juego.cartas.*
import elementos-del-juego.sets.*


class Personaje {
	const property nombre
    const property presentacion
    const property imagen
    const property set // para el setBrujo o setCazador
}

object registroPersonajes {
    // Los brujos
    const property morgan = new Personaje(nombre = "Morgan", presentacion = "El Heredero del Vacío", imagen = "morgan.png", set = setBrujo)
    const property sailor = new Personaje(nombre = "Sailor", presentacion = "La Hechicera de la Luna", imagen = "sailor.png", set = setBrujo)
    const property geralt = new Personaje(nombre = "Geralt", presentacion = "El Invocador", imagen = "geralt.png", set = setBrujo)

    // Los cazadores
    const property john = new Personaje(nombre = "John", presentacion = "El Veterano", imagen = "john.png", set = setCazador)
    const property kate = new Personaje(nombre = "Kate", presentacion = "La Estratega", imagen = "kate.png", set = setCazador)
    const property ethan = new Personaje(nombre = "Ethan", presentacion = "El Tirador de Élite", imagen = "ethan.png", set = setCazador)

    method todos() = self.brujos() + self.cazadores()
	method brujos() = [morgan, sailor, geralt]
	method cazadores() = [john, kate, ethan]
}