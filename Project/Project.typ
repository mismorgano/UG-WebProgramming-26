

#set text(lang: "es", font: "Libertinus Serif", size: 13pt)
#set par(justify: true)
#show link: set text(rgb(223, 4, 146))

#show heading: set text(fill: navy)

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

#set document(
  title: [Reporte de proyecto final de programación web],
  author: "Antonio Barragán Romero",
  description: [Reporte descriptivo de la aplicación web desarrollada requerida],
)

= Proyecto final - Desarrollo de una web app

== Problema

La mayoría de los *estudiantes universitarios* carecen de tiempo y dinero por diversos motivos,
algo que se ve reflejado en sus hábitos de alimentación.

Un aspecto importante de estos hábitos de alimentación es lo nutritivo que pueden ser dichos alimentos.
No es ninguna noticia que dado dichos limites se opte por consumir productos rápidos y baratos lo cual
a menudo se traduce en consumir alimentos poco nutritivos.
Lo cual es claro que dicho habito mantenido por varios años y durante una etapa tan importante afectara el
desarrollo. Dicho malestar se puede resumir en:

- Los estudiantes comen lo que les quite el hambre.
- Priorizan cantidad sobre calidad.
- Aprender a comer saludable lleva tiempo y esfuerzo.

Aunque Actualmente el auto-cuidado es un aspecto mas visible para dichos estudiantes gracias a las
redes sociales, el llevarlo a la practica requiere un fuerzo que no siempre es posible realizar.
Es por ello que es necesario minimizar dicho esfuerzo, para que así mas estudiantes opten por consumir
alimentos mas nutritivos que permiten un mejor desarrollo.

Aunque hay iniciativas de aplicaciones que podrían entrar en la categoría de _solución_ al problema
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
una aplicación que permita crear una lista de compras (idealmente semanal)
la cual tendrá seguimiento/resumen de lo nutritivo de los alimentos agregados a dicha lista,
permitiendo a su vez la posibilidad de cambiar los productos por alternativas más saludables.
Dicha lista de compras (semanal) se podrá guardar y así tener una idea de lo saludable que ha sido
la alimentación a lo largo del tiempo.
