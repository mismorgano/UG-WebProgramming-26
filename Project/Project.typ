// document setup
#set text(lang: "es", font: "Libertinus Serif", size: 13pt)
#set par(justify: true)
#show link: set text(rgb(223, 4, 146))

#show heading: set text(fill: rgb("#264653"))
#set heading(numbering: (..nums) => {
  if nums.pos().len() >= 2 {
    numbering("1.1", ..nums.pos().slice(1))
  }
})
// Full-width colored banner with white text
#show heading.where(level: 1): it => block(
  fill: rgb("#1d3557"),
  width: 100%,
  inset: 10pt,
  radius: 4pt,
  text(fill: white, it),
)

// Left accent bar with a light tinted background
#show heading.where(level: 2): it => block(
  fill: rgb("#f1faee"),
  stroke: (left: 4pt + rgb("#2a9d8f")),
  width: 100%,
  inset: (x: 10pt, y: 6pt),
  text(fill: rgb("#264653"), it),
)

// Bottom border underline with dark teal text
#show heading.where(level: 3): it => block(
  width: 75%,
  stroke: (bottom: 1.5pt + rgb("#2a9d8f")),
  inset: (bottom: 4pt, top: 4pt),
  text(fill: rgb("#264653"), it),
)

#set document(
  title: [Reporte de proyecto final de programación web],
  author: "Antonio Barragán Romero",
  description: [Reporte descriptivo de la aplicación web desarrollada requerida],
)

// Document functions
#let requirements_counter = counter("FR")
#requirements_counter.step()

#let requirements_numbering(.., last) = {
  requirements_counter.step()

  let sn = str(last)
  "FR-" + ("0" * (2 - sn.len())) + sn
}

#let non_functional_req_count = counter("NFR")
#non_functional_req_count.step()

#let non_functional_req_numbering(.., last) = {
  non_functional_req_count.step()
  let sn = str(last)
  "NFR-" + ("0" * (2 - sn.len())) + sn
}

#let enum_to_table(counter, columns: (auto, 1fr), header: ("ID", "Requisito"), list_content) = {
  // Filter out whitespace/parbreak elements to get only enum.item nodes or list.item nodes
  // For two column tables
  if columns.len() == 2 {
    let items = list_content.children.filter(it => it.func() == enum.item or it.func() == list.item)

    table(
      columns: columns,
      align: left + horizon,
      table.header(..header.map(h => [*#h*])),
      ..items.map(item => (context counter.display(requirements_numbering), item.body)).flatten(),
    )
  } else if columns.len() == 3 {
    let items = list_content.children.filter(it => it.func() == terms.item)

    table(
      columns: columns,
      align: left + horizon,
      table.header(..header.map(h => [*#h*])),
      ..items
        .map(item => (context counter.display(requirements_numbering), emph(item.term), item.description))
        .flatten(),
    )
  }
}

#let table_req = enum_to_table.with(requirements_counter)
#let table_cat_req = enum_to_table.with(
  non_functional_req_count,
  columns: (auto, 1fr, 2fr),
  header: ("ID", "Categoría", "Requisito"),
)

= Proyecto final - Desarrollo de una web app

== Problema

La mayoría de los *estudiantes universitarios* _carecen de tiempo y dinero_ por diversos motivos,
algo que se ve reflejado en sus hábitos de alimentación.

Un aspecto importante de estos hábitos de alimentación es lo nutritivo que pueden ser dichos alimentos.
No es ninguna noticia que dado dichos limites se opte por consumir productos rápidos y baratos lo cual
a menudo se traduce en consumir alimentos poco nutritivos.
Lo cual es claro que dicho habito mantenido por varios años y durante una etapa tan importante afectara el
desarrollo. Dicho malestar se puede resumir en:

- _Los estudiantes comen lo que les quite el hambre._
- _Priorizan cantidad sobre calidad._
- _Aprender a comer saludable lleva tiempo y esfuerzo._

Aunque Actualmente el auto-cuidado es un aspecto mas visible para dichos estudiantes gracias a las
redes sociales, el llevarlo a la practica requiere un fuerzo que no siempre es posible realizar.
Es por ello que es necesario _minimizar dicho esfuerzo_, para que así mas estudiantes opten por consumir
alimentos mas nutritivos que permiten un mejor desarrollo.

Aunque hay iniciativas de aplicaciones que podrían entrar en la categoría de "solución" al problema
anteriormente descrito como #link("https://yuka.io/en/")[Yuka] y #link("https://www.foodvisor.io/en/")[foodvisor]
sus objetivos y audiencia son ligeramente distintos.
Es por ello que pensamos que desarrollar una aplicación (_y en español_) que intente resolver
dicha problemática es una buena idea.


== Propuesta de solución

En principio la idea original era muy _ambiciosa_, se quería desarrollar un sistema de recomendación de alimentos
dados los objetivos que el estudiante quisiera cumplir.
Dichos objetivos podrían ser genéricos/categorizados, o incluso mejor basarse en requerimientos nutricionales específicos.

Dada la complejidad de la idea anterior y los limites de tiempo se opto por una idea mas _realista_, que, sim embargo
seria una base sobre la cual extender hasta alcanzar el objetivo original:
_una aplicación que permita crear una lista de compras (idealmente semanal)
la cual tendrá seguimiento/resumen de lo nutritivo de los alimentos agregados a dicha lista,
permitiendo a su vez la posibilidad de cambiar los productos por alternativas más saludables.
Dicha lista de compras (semanal) se podrá guardar y así tener una idea de lo saludable que ha sido
la alimentación a lo largo del tiempo._


== Requisitos

Dado las  problemáticas planteadas al inicio y la propuesta de solución, la web app debe orientarse
a tener las siguientes *características*:

- Rápido, gratis, mobile-first(pensando que se usara principalmente a través de un navegador móvil), reducir al mínimo escribir.
- Puntuación/categoría de la calidad del producto visible (ya sea al lado del nombre u información importante).
- Explicaciones claras y sencillas, sugerencias concretas, nada de tecnicismos nutricionales.
- Interfaz, idioma y catalogo principalmente en español.
- Lista semanal de compras, información nutricional/puntuación al momento, si se alcanzo el objetivo.
- Motor para intercambiar opciones basado en reglas (preestablecidas) y vista previa de la puntuación.
- Historial de lista de compras, tendencias de consumo, mostrar comparativa de semana a semana.
- Capturar y estructurar los datos para poder extender en el futuro (el sistema de recomendación).

=== Requisitos funcionales

Dadas las características anteriores podemos categorizar los requisitos como sigue:

==== Catalogo y búsqueda

#table_req[
  - Buscar el catalogo de _productos_ (Open Food Facts) y de _alimentos en crudo, por nombre en español_ bajo el mismo widget/elemento.
  - La _búsqueda_ es _insensible acentos_, _tolerante a errores tipográficos y palabras parciales, y entiende sinónimos comunes_.
  - Se pueden _filtrar_ resultados por _tipo de fuente_ (empaquetado, fresco) y _grupo de alimenticio_.
  - Cada _resultado_ muestra _información de producto_ como: _nombre, marca, calorías, proteína por 100g, etc y un indicador de calidad_,
    que permitirá comparar con facilidad.
  - Vista detallada del producto: _tabla nutrimental por 100g, porciones disponibles, NOM-051 etiquetado, NutriScore/NOVA y una nota sobre la
    integridad de la información_.
  - Valores faltantes se muestran como _si dato/no disponible_.
  - Se incluye al menos 100 _alimentos crudos_ con porciones domesticas (1 huevo, 1 tortilla).
  - Se puede _buscar por categoría_ sin necesidad de escribir (botón o etiqueta).
  - Mostrar _atribución a (Open Food Facts)_ y la fecha del catalogo.
  - _Alimentos recientes y favoritos_ para facilitar su adición.
  - _Escaneo de barras_ para encontrar producto empaquetado.
]

==== Lista semanal de compras y seguimiento nutricional en vivo

#table_req[
  - Crear una _lista semanal_ con valores editable y predeterminados: _semana de lunes a domingo, 1 persona, 7 dias_.
  - Agregar una _cantidad de alimento_ en _gramos, porción o piezas_: la UI da una vista previa de los equivalentes en gramos y proteínas antes de confirmar.
  - _Editar_ la cantidad o _quitar_ cualquier elemento. Agregar un elemento ya existente aumenta la cantidad en lugar de crear duplicado.
  - _Total_ de la información nutricional (_calorías, proteínas, grasa/lípidos, grasas saturadas, carbohidratos, azucares, fibra, sodio, etc_) se actualiza
    después de cada cambio.
  - Una _puntuación_ de lo saludable que es la _lista de compras_ (0 - 100 y una letra como categoría de lo buena que es) que se actualiza
    después de cada cambio, junto con un desglose () y una explicación simple.
  - _Objetivos nutricionales ajustables_ con valores predeterminados razonables; los totales se comparan como promedios diarios por persona para el período de la lista.
  - El _logro de los objetivos_ se muestra _por nutriente_ (proteína, calorías, fibra, sodio, etc), con estados de _sobre_ o _bajo_ objetivo.
  - Marcar elementos _alto riesgo, bajo valor_ (alto en sodio, alto en azucares) y mostrar que elementos contribuyen mas al problema.
  - _Guardar automáticamente_ cada cambio; la ultima lista se abre de manera automática.
  - Mostrar _resumen final_: _totales agregados, objetivos cumplidos, puntuación, problemas principales, fortalezas principales_.
  - Iniciar una _nueva lista semanal_ basada en la _anterior (copiar)_.
  - _Estimación de costo y seguimiento del presupuesto semanal_.
  - _Compartir o exportar_ la lista (texto, imagen, PDF).
]

==== Intercambios saludables

#table_req[
  - Para cada elemento de la lista, _ofrecer hasta 3 alternativas saludables del catalogo_.
  - _Candidatos_(de la alternativas) se _basan en reglas_: mismo grupo alimenticio, misma función, mayor calidad, y densidad energética (calorías) comparable;
    alimentos sin suficiente información se excluyen.
  - Cada sugerencia _señala porque es mejor_(o es buena opción; menos sodio, mas fibra, etc) con la diferencia numérica.
  - _Vista previa del efecto_ en la puntuación de la lista y el alcance de objetivos antes de confirmar.
  - _Remplazo a un solo toque mantiene la misma cantidad_ en gramos: se puede cambiar después.
  - _Deshacer_ el ultimo remplazo.
  - _Descartar_ una sugerencia ('no me interesa'); los descartes se registran como _eventos_.
  - _Intercambios que respetan las preferencias_ dietéticas, el presupuesto, los alérgenos o los objetivos.
]

==== Historial de listas semanales y tendencias

#table_req[
  - Finalizada una listo se _guarda un snapshot inmutable_ de ella (alimentos, cantidades, valores por 100g usados, version de puntuación).
  - Semanas guardadas se enumeran con en _rango de fechas(de la semana), puntuación y principales marcadores_.
  - Una _semana guardada_ se abre en _solo lectura tal cual fue terminada_, incluso si el catalogo cambio.
  - _Vista de tendencias_: puntuación de la lista, y promedios diarios clave (proteínas, calorías, fibra, sodio) a lo largo de las ultimas semanas.
  - _Eliminación_ de una semana guardada.
  - _Comparación_ lado a lado _entre dos semanas_.
  - _Generar información util/comparativa_.
]

==== Identidad, privacidad y recomendación

#table_req[
  - Identidad de _persona anónimas_ (sin cuenta) _persiste en el dispositivo_; información personal no requerida.
  - El estudiante puede _exportar o eliminar_ toda su información.
  - Mostrar un _aviso claro_ de que la orientación es _informacional_ y *no un consejo medico*.
  - _Cuenta_ opcional para _sincronizar entre dispositivos_.
  - _Selección de objetivo_ (mas proteína, menos sodio, mas fibra, dentro del presupuesto) o _configuración de objetivos personalizados_.
  - _Recomendación de alimentos por objetivos_ y llenado de la lista de compras ('te faltan 20g de fibra', 'agrega..').
  - _Planificación semanal_ de comidas basada en la lista de compras.
]

=== Requisitos no funcionales


#table_cat_req[
  / Usabilidad: Un nuevo estudiante (usuario) _crea una lista de al menos 3 elementos en menos de 3 minutos_; agregar un alimento conocido
    toma _a lo más 3 interacciones_ desde que comienza la búsqueda.
  / Localización: La mayoría del texto de la _UI_ esta en _es:mx_ con _vocabulario mexicano_; formato numérico de la region, términos
    nutricionales tiene explicaciones sencillas (una linea).
  / Accesibilidad y capacidad de respuesta: _Mobile-first_ desde un ancho de 360px; _acciones_ principales _a una sola mano_;
    bajo WCAG (web content accessibility guidelines) 2.1 AA _contraste y soporte de teclado_;
    _color_ no es el único _indicador_ (_iconos y texto_ lo acompañan)
  / Rendimiento: _Búsqueda al p95_ (percentil 95) tardan menos de 400ms del lado del servidor; _mutación de la lista y análisis re calculado al p95_
    abajo de 500ms; contenido inicial a lo mas 2.5s en red 4G restringida; JS inicial pesa menos de 300KB gzipped.
  / Precision de los datos: _Nutrientes desconocidos_ se quedan _null_ y nunca se procesan como 0; las _unidades están normalizadas a g y mg por cada 100g_;
    valores inverosímiles se descartan en ETL; operaciones aritméticas usan tipo de datos decimales; todo numero mostrado se remonta a una fuente
    y una version del catalogo.
  / Ciclo de vida de los datos: _ETL_ es _idempotente_ (mismo resultado si se ejecuta varias veces); alimentos se _desactivan_ _nunca se eliminan_;
    cada _ejecución es auditada_; una ejecución es rechazada si el conteo de renglones es menor al 70% de la anterior.
  / Limites de los recursos: Huella de _PostgresSQL por debajo de 150MB_; _API container_ por _debajo de 256MB de RAM_; los _datos en crudo nunca se
    almacenan o descomprimen en el entorno de ejecución_; las imágenes del producto no se almacenan (esto si me interesa).
  / Resiliencia: La UI muestra un _estado de 'cargando'_ en arranques fríos/lentos; _guardados fallidos_ se _repiten_ y mantienen el estado local;
    historial de solo lectura es visible desde cache cuando la API es lenta.
  / Privacidad y legalidad: No personal data en el MVP; _solo HTTPS_; limites a endpoints públicos; mostrar _atribución ODbL_; mostrar _aviso legal de salud_;
    _Revisar el cumplimiento de la ley mexicana de protección de datos_ (LFPDPPP) antes de agregar cuentas.
  / Explicabilidad: Cada _puntuación y_ cada _intercambio_ tiene una explicación clara y sencilla; la formula de _puntuación es visible en la UI_ (¿Cómo se calcula?).
  / Mantenibilidad: _Solución por capas_ (dominio, aplicación, infraestructura, API); puntuación, matemáticas nutricionales, lógica de intercambio son puras
    y unit-tested al 85% de cobertura o mejor; _pesos y umbrales viven en la configuración_; el esquema cambia solo a través de migraciones.
  / Observabilidad: _Logs estructurados_; endpoints liveness (supervivencia) y readlness (disponibilidad) (para monitorear el estado de salud de la API);
    _tabla ETL auditada_; version de puntaje en cada respuesta de análisis.
  / Portabilidad: `podman compuse up` funciona desde un clon nuevo; toda la _configuración a través de variables de entorno_ y secretos; _ETL se ejecuta_ desde
    un perfil _separada_ (opcional).
  / Extensibilidad: Los _hooks para un sistema de recomendación basado en objetivos existen en el modelo de datos del MVP_, por lo cual el sistema de
    recomendación se añade por _extension en lugar de rescribir_.
]
