/* Platos típicos de cada época y zona de España, para el saludo del inicio y la pestaña Recetas de ShopList360.
   [nombre, desde 'MM-DD', hasta 'MM-DD', zonas ('' = toda España), emoji]
   La zona la elige cada persona en Recetas y se guarda solo en su móvil. No se usa la ubicación. */
window.PLATOS360 = {
  zonas: [
    ['', 'Toda España'], ['and', 'Andalucía'], ['ara', 'Aragón'], ['ast', 'Asturias y Cantabria'], ['bal', 'Baleares'],
    ['can', 'Canarias'], ['cyl', 'Castilla y León'], ['clm', 'Castilla-La Mancha'], ['cat', 'Cataluña'],
    ['val', 'Comunidad Valenciana'], ['ext', 'Extremadura'], ['gal', 'Galicia'], ['mad', 'Madrid'], ['mur', 'Murcia'],
    ['nav', 'Navarra y La Rioja'], ['vas', 'País Vasco']
  ],
  platos: [
    // Toda España
    ['Roscón de Reyes', '01-01', '01-06', '', '👑'],
    ['Cocido madrileño', '11-15', '02-28', '', '🍲'],
    ['Lentejas', '10-15', '03-15', '', '🥣'],
    ['Crema de verduras', '10-15', '03-31', '', '🥕'],
    ['Torrijas', '03-10', '04-25', '', '🍞'],
    ['Potaje de vigilia', '03-01', '04-20', '', '🥘'],
    ['Pisto', '05-01', '09-30', '', '🍅'],
    ['Ensalada mixta', '05-01', '09-15', '', '🥗'],
    ['Gazpacho', '06-01', '09-15', '', '🍅'],
    ['Ensaladilla rusa', '06-01', '09-15', '', '🥗'],
    ['Paella valenciana', '06-01', '09-30', '', '🥘'],
    ['Tortilla de patatas', '01-01', '12-31', '', '🍳'],
    ['Crema de calabaza', '10-01', '12-15', '', '🎃'],
    ['Risotto de setas', '10-01', '11-30', '', '🍄'],
    ['Castañas asadas', '10-15', '11-30', '', '🌰'],
    ['Cordero asado', '12-15', '12-31', '', '🍖'],
    ['Polvorones caseros', '12-01', '12-24', '', '🍪'],
    ['Arroz con leche', '01-01', '12-31', '', '🍮'],
    // Andalucía
    ['Salmorejo', '05-01', '09-30', 'and', '🍅'],
    ['Pescaíto frito', '06-01', '09-15', 'and', '🐟'],
    ['Pestiños', '12-01', '12-31', 'and', '🍯'],
    ['Pestiños', '03-10', '04-20', 'and', '🍯'],
    ['Berza', '11-01', '02-28', 'and', '🍲'],
    // Aragón
    ['Ternasco asado', '12-01', '12-31', 'ara', '🍖'],
    ['Migas aragonesas', '11-01', '03-15', 'ara', '🍳'],
    ['Crespillos', '03-01', '04-20', 'ara', '🌿'],
    // Asturias y Cantabria
    ['Fabada asturiana', '11-01', '03-15', 'ast', '🫘'],
    ['Cachopo', '01-01', '12-31', 'ast', '🥩'],
    ['Frixuelos', '02-01', '03-10', 'ast', '🥞'],
    ['Cocido montañés', '11-01', '03-15', 'ast', '🍲'],
    // Baleares
    ['Sopes mallorquines', '10-15', '03-15', 'bal', '🥣'],
    ['Frit mallorquí', '11-01', '01-31', 'bal', '🍳'],
    ['Bunyols de vent', '10-20', '11-01', 'bal', '🍩'],
    ['Panades', '03-10', '04-25', 'bal', '🥟'],
    ['Tumbet', '06-01', '09-30', 'bal', '🍆'],
    ['Coca de trempó', '06-01', '09-15', 'bal', '🥧'],
    ['Ensaïmada', '12-15', '01-06', 'bal', '🥐'],
    // Canarias
    ['Papas arrugadas con mojo', '01-01', '12-31', 'can', '🥔'],
    ['Puchero canario', '11-01', '03-15', 'can', '🍲'],
    ['Sancocho canario', '03-10', '04-20', 'can', '🐟'],
    ['Truchas de batata', '12-01', '12-31', 'can', '🥟'],
    // Castilla y León
    ['Lechazo asado', '12-01', '12-31', 'cyl', '🍖'],
    ['Sopa castellana', '11-01', '03-15', 'cyl', '🥣'],
    ['Hornazo', '04-01', '04-30', 'cyl', '🥧'],
    // Castilla-La Mancha
    ['Gachas manchegas', '11-01', '02-28', 'clm', '🥣'],
    ['Pisto manchego', '06-01', '09-30', 'clm', '🍅'],
    ['Migas de pastor', '11-01', '03-15', 'clm', '🍳'],
    // Cataluña
    ['Escudella i carn d\'olla', '12-01', '02-28', 'cat', '🍲'],
    ['Calçots con salsa romesco', '01-10', '03-31', 'cat', '🧅'],
    ['Crema catalana', '03-10', '03-19', 'cat', '🍮'],
    ['Coca de Sant Joan', '06-15', '06-24', 'cat', '🥧'],
    ['Panellets', '10-20', '11-01', 'cat', '🌰'],
    ['Pa amb tomàquet', '05-01', '09-30', 'cat', '🍅'],
    ['Canelones de Sant Esteve', '12-20', '12-26', 'cat', '🍝'],
    // Comunidad Valenciana
    ['Buñuelos de calabaza', '03-01', '03-19', 'val', '🍩'],
    ['Arroz al horno', '10-15', '03-31', 'val', '🥘'],
    ['Horchata con fartons', '06-01', '09-15', 'val', '🥛'],
    ['Mona de Pascua', '03-20', '04-25', 'val', '🥚'],
    ['Arroz a banda', '05-01', '09-30', 'val', '🥘'],
    // Extremadura
    ['Migas extremeñas', '11-01', '03-15', 'ext', '🍳'],
    ['Caldereta de cordero', '11-01', '03-15', 'ext', '🍲'],
    ['Gazpacho extremeño', '06-01', '09-15', 'ext', '🍅'],
    // Galicia
    ['Pulpo a la gallega', '01-01', '12-31', 'gal', '🐙'],
    ['Caldo gallego', '10-15', '03-31', 'gal', '🥣'],
    ['Lacón con grelos', '01-15', '03-05', 'gal', '🍖'],
    ['Filloas', '02-01', '03-05', 'gal', '🥞'],
    ['Empanada gallega', '06-01', '09-15', 'gal', '🥧'],
    // Madrid
    ['Bocadillo de calamares', '01-01', '12-31', 'mad', '🥖'],
    ['Rosquillas de San Isidro', '05-05', '05-15', 'mad', '🍩'],
    ['Callos a la madrileña', '11-01', '02-28', 'mad', '🍲'],
    // Murcia
    ['Zarangollo', '05-01', '09-30', 'mur', '🍳'],
    ['Pastel de carne murciano', '01-01', '12-31', 'mur', '🥧'],
    ['Paparajotes', '03-15', '06-15', 'mur', '🍋'],
    // Navarra y La Rioja
    ['Menestra de verduras', '03-15', '06-15', 'nav', '🥦'],
    ['Patatas a la riojana', '10-15', '03-15', 'nav', '🥔'],
    ['Pimientos del piquillo rellenos', '09-01', '11-30', 'nav', '🌶️'],
    // País Vasco
    ['Marmitako', '06-01', '09-30', 'vas', '🐟'],
    ['Bacalao al pil-pil', '03-01', '04-20', 'vas', '🐟'],
    ['Talo con chistorra', '12-15', '12-21', 'vas', '🌭'],
    ['Porrusalda', '10-15', '03-15', 'vas', '🥣']
  ],
  zona: function () {
    try { var z = localStorage.getItem('shoplist360-zona'); if (z !== null) return z; } catch (e) {}
    try { if (Intl.DateTimeFormat().resolvedOptions().timeZone === 'Atlantic/Canary') return 'can'; } catch (e) {}
    return '';
  },
  // Platos de hoy: primero los de tu zona, luego los de toda España
  hoy: function (fecha) {
    var d = fecha || new Date(), md = ('0' + (d.getMonth() + 1)).slice(-2) + '-' + ('0' + d.getDate()).slice(-2), z = this.zona();
    var en = function (a, b) { return a <= b ? (md >= a && md <= b) : (md >= a || md <= b); };
    var vale = this.platos.filter(function (p) { return en(p[1], p[2]) && (!p[3] || p[3] === z); });
    var largo = function (p) { var a = p[1], b = p[2]; var n = function (s) { var x = s.split('-'); return (+x[0]) * 31 + (+x[1]); }; var l = n(b) - n(a); return l < 0 ? l + 372 : l; };
    var orden = function (p) { return (p[3] ? 0 : 1000) + largo(p); }; // los de tu zona y los de época más corta, primero
    var vistos = {};
    return vale.sort(function (a, b) { return orden(a) - orden(b); }).filter(function (p) { if (vistos[p[0]]) return false; vistos[p[0]] = 1; return true; });
  },
  slug: function (n) { return String(n).normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, ''); },
  nombreZona: function (z) { var x = this.zonas.filter(function (q) { return q[0] === z; })[0]; return x ? x[1] : ''; }
};
