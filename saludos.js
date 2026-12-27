/* Frases del saludo del inicio de ShopList360 (las usa saludo360.js). Sin botones: solo un enlace discreto a la receta.
   Al mediodía y por la tarde propone un plato típico de estos días en tu zona (platos.js). */
window.SALUDOS360 = {
  frases: [
    { cuando: { franja: ['madrugada'] }, e: '🦉', t: '¿Antojo de madrugada?', s: 'Apúntalo ahora y mañana no se te olvida en el súper.' },
    { cuando: { franja: ['manana'] }, e: '🥐', t: '¿Falta algo para el desayuno?', s: 'Leche, pan, café… Apúntalo antes de que se acabe.' },
    { cuando: { franja: ['noche'] }, e: '🌙', t: '¿Se ha acabado algo hoy?', s: 'Apúntalo antes de dormir y mañana no se olvida.' },
    { cuando: { franja: ['noche'] }, e: '📝', t: 'Mañana, compra sin pensar', s: 'Deja la lista hecha esta noche y te ahorras el «¿qué faltaba?».' },
    { cuando: { dias: [5], franja: ['tarde', 'noche'] }, e: '🍕', t: '¿Compra para el finde?', s: 'Pizza, picoteo, desayunos largos… Que no falte de nada.' },
    { cuando: { dias: [6], franja: ['manana'] }, e: '🧺', t: 'Sábado de mercado', s: 'Fruta, verdura y lo que haga falta para la semana.' },
    { cuando: { dias: [0], franja: ['noche'] }, e: '🗓️', t: 'Prepara la compra de la semana', s: 'Los domingos son el mejor momento para dejarla lista.' },
    { cuando: { desde: '12-15', hasta: '12-23' }, e: '🍬', t: 'Turrones, cava y polvorones', s: 'Que no te pille el día 24 sin lo de siempre.' },
    { cuando: { desde: '12-29', hasta: '12-31' }, e: '🍇', t: '¿Uvas para las doce?', s: 'Doce por persona. Y alguna de reserva, por si acaso.' },
    { cuando: { desde: '01-02', hasta: '01-05' }, e: '👑', t: '¿Roscón para Reyes?', s: 'Con nata o sin nata, pero apuntado en la lista.' },
    { cuando: { desde: '06-21', hasta: '09-10' }, e: '🍉', t: 'Compra de verano', s: 'Sandía, hielo, cremas solares… ¿Qué falta para la playa?' },
    { cuando: { desde: '09-01', hasta: '09-15' }, e: '🎒', t: 'Vuelta al cole', s: 'Material, almuerzos y meriendas: todo en una cesta compartida.' },
    { cuando: { desde: '10-25', hasta: '10-31' }, e: '🎃', t: 'Castañas y panellets', s: 'Llega Todos los Santos: ¿qué falta para la fiesta?' }
  ],
  // Plato típico de hoy (cambia cada día y en cada franja): «Buscar la receta» abre Recetas con ese plato
  extra: function (ahora) {
    var P = window.PLATOS360; if (!P) return [];
    var todos = P.hoy(ahora), deZona = todos.filter(function (p) { return p[3]; });
    var l = deZona.length ? deZona : todos; if (!l.length) return []; // si has elegido zona, sus platos van primero
    var z = P.zona(), dia = ahora.getFullYear() * 400 + ahora.getMonth() * 32 + ahora.getDate();
    var frase = function (p, franja, t) {
      var esZona = p[3] && z === p[3];
      return { cuando: { franja: [franja], dias: [0, 1, 2, 3, 4, 5, 6] }, e: p[4] || '🍽️', t: t.replace('{p}', p[0].charAt(0).toLowerCase() + p[0].slice(1)),
        s: esZona ? 'Lo típico estos días en ' + P.nombreZona(z) + '. Busca la receta y apunta lo que falte.' : 'Muy de estos días. Busca la receta y apunta lo que falte.',
        l: { txt: 'Buscar la receta', href: '#plato=' + encodeURIComponent(p[0]).replace(/'/g, '%27') } };
    };
    var a = l[dia % l.length], b = l[(dia + 1) % l.length];
    return [frase(a, 'mediodia', '¿Y si hoy toca {p}?'), frase(b, 'tarde', 'Para cenar o para mañana: {p}'), frase(a, 'manana', 'Idea para hoy: {p}')];
  }
};
