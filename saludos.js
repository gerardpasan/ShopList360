/* Frases del saludo del inicio de ShopList360 (las usa saludo360.js). */
window.SALUDOS360 = {
  boton: 'btn pri',
  frases: [
    { cuando: { franja: ['madrugada'] }, e: '🦉', t: '¿Antojo de madrugada?', s: 'Apúntalo ahora y mañana no se te olvida en el súper.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { franja: ['manana'] }, e: '🥐', t: '¿Falta algo para el desayuno?', s: 'Leche, pan, café… Apúntalo antes de que se acabe.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { franja: ['manana'] }, e: '☕', t: 'Café en mano, lista en el móvil', s: 'Así la compra se hace sola cuando pases por la tienda.', b: { txt: 'Nueva cesta', click: '[data-act=nueva]' } },
    { cuando: { franja: ['mediodia'] }, e: '🍝', t: '¿Qué se come hoy?', s: 'Si te falta algo para la receta, apúntalo y quien pase por el súper lo verá.', b: { txt: 'Ver recetas', href: '#recetas' } },
    { cuando: { franja: ['mediodia'] }, e: '🥗', t: 'Hora de comer', s: '¿Se ha acabado algo? Un toque y queda en la lista de todos.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { franja: ['tarde'] }, e: '🛒', t: '¿Pasas por el súper de camino?', s: 'Echa un vistazo a la lista antes de entrar.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { franja: ['tarde'] }, e: '🧺', t: 'La compra, sin papelitos', s: 'Lo que marques como comprado se tacha para todos al momento.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { franja: ['noche'] }, e: '🌙', t: '¿Se ha acabado algo hoy?', s: 'Apúntalo antes de dormir y mañana no se olvida.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { franja: ['noche'] }, e: '📝', t: 'Mañana, compra sin pensar', s: 'Deja la lista hecha esta noche y te ahorras el «¿qué faltaba?».', b: { txt: 'Nueva cesta', click: '[data-act=nueva]' } },
    { cuando: { dias: [5], franja: ['tarde', 'noche'] }, e: '🍕', t: '¿Compra para el finde?', s: 'Pizza, picoteo, desayunos largos… Que no falte de nada.', b: { txt: 'Nueva cesta', click: '[data-act=nueva]' } },
    { cuando: { dias: [6], franja: ['manana', 'mediodia'] }, e: '🧺', t: 'Sábado de mercado', s: 'Fruta, verdura y lo que haga falta para la semana.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { dias: [0], franja: ['tarde', 'noche'] }, e: '🗓️', t: 'Prepara la compra de la semana', s: 'Los domingos son el mejor momento para dejarla lista.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { desde: '12-15', hasta: '12-23' }, e: '🍬', t: 'Turrones, cava y polvorones', s: 'Que no te pille el día 24 sin lo de siempre.', b: { txt: 'Nueva cesta', click: '[data-act=nueva]' } },
    { cuando: { desde: '12-29', hasta: '12-31' }, e: '🍇', t: '¿Uvas para las doce?', s: 'Doce por persona. Y alguna de reserva, por si acaso.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { desde: '01-02', hasta: '01-05' }, e: '👑', t: '¿Roscón para Reyes?', s: 'Con nata o sin nata, pero apuntado en la lista.', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { desde: '06-21', hasta: '09-10' }, e: '🍉', t: 'Compra de verano', s: 'Sandía, hielo, cremas solares… ¿Qué falta para la playa?', b: { txt: 'Ver mis cestas', href: '#cestas' } },
    { cuando: { desde: '09-01', hasta: '09-15' }, e: '🎒', t: 'Vuelta al cole', s: 'Material, almuerzos y meriendas: todo en una cesta compartida.', b: { txt: 'Nueva cesta', click: '[data-act=nueva]' } },
    { cuando: { desde: '10-25', hasta: '10-31' }, e: '🎃', t: 'Castañas y panellets', s: 'Llega Todos los Santos: ¿qué falta para la fiesta?', b: { txt: 'Ver mis cestas', href: '#cestas' } }
  ]
};
