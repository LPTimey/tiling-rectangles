#set document(
  title: "UV-Abbildung und Texturorientierung",
  author: "Tim Ruland",
  description: "Geometrische Berechnung einer streckungsfreien Texturabbildung",
  keywords: ("UV-Abbildung", "Textur", "Geometrie"),
  date: datetime.today(),
)

#set page(
  paper: "a4",
  numbering: "1",
)

#set text(
  lang: "de",
  size: 11pt,
)

#set par(
  justify: true,
  leading: 0.7em,
)

#set heading(numbering: "1.1.1")


//----------------------------------------------------------\\
//                     Nutzer Variablen                     \\
//----------------------------------------------------------\\
#let width-outer = 237.8
#let height-outer = 50
#let wish-dir = 315deg
#let wish-stack-count = 2
#let wish-inline-count = 2

#let angle-is-flexible = true
#let inline-count-is-flexible = true

//----------------------------------------------------------\\
//----------------------------------------------------------\\



//---------------------------------------------------------\\
//                         Content                         \\
//---------------------------------------------------------\\

#title()

= Nutzer-Vorgaben

#pad(left: 2em)[
  Gesamtbreite: $X = #width-outer "mm"$

  Gesamthöhe: $Y = #height-outer "mm"$

  Gewünschte Stapelgröße: $m = #wish-stack-count$

  Gewünschte Reihengröße: $n = #wish-inline-count$ #if inline-count-is-flexible { [(flexibel)] }

  Gewünschte Texturorientierung: $phi = #wish-dir.deg() degree$ #if angle-is-flexible { [(flexibel)] }

  Textur: $T$
]

= Geometrie

#pad(left: 2em)[
  Äußeres Rechteck $O$ mit den Abmessungen
  $X times Y$ und den Eckpunkten:

  $
    A = (0, 0), space
    B = (0, Y), space
    C = (X, Y), space
    D = (X, 0)
  $

  $
    x in [0,X],space y in [0,Y]\
    "UV"(x,y)_"default" = x/X times y/Y
  $
]

= Randbedingungen

#pad(left: 2em)[
  Gegenüberliegende Ränder und Eckpunkte besitzen
  identische UV-Koordinaten modulus 1:

  $
    forall y "UV"(0, y) & equiv "UV"(X, y) & space mod 1 \
    forall x "UV"(x, 0) & equiv "UV"(x, Y) & space mod 1 \
                "UV"(A) & equiv "UV"(D)    & space mod 1 \
                "UV"(B) & equiv "UV"(C)    & space mod 1
  $
]

= Gesucht

#pad(left: 2em)[
  - Eine UV-Abbildung $"UV": [0,X]times[0,Y] -> [0,1]^2$ welche jeder Position im Rechteck eine Texturkoordinate zuordnet.

  - Ein streckungsfreies Seitenverhältnis $R$ für die Textur $T$.
]

= Berechnungen

#let correct-angle = calc.atan((width-outer / wish-inline-count) / height-outer)
#let correct-angles = (correct-angle, 180deg - correct-angle, 180deg + correct-angle, 360deg - correct-angle)
#let wish-angle-correct = correct-angles.any(angle => angle == wish-dir)

#let correct-inline-count = width-outer * calc.abs(calc.tan(wish-dir)) / height-outer
#let angle-can-even-be-clean = calc.abs(correct-inline-count - calc.round(correct-inline-count)) < 0.000001
#let wish-inline-count-correct = angle-can-even-be-clean and correct-inline-count == wish-inline-count

#let input-correct = wish-angle-correct and wish-inline-count-correct

== Input Check
Sind die Wunschwerte umsetzbar

=== Wunschdrehung $phi$

Die gewünschte Texturorientierung beträgt
$phi = #wish-dir.deg() degree$.
Bei der vorgegebenen Reihengröße $n = #wish-inline-count$
ergibt sich für eine streckungsfreie Abbildung der geometrisch passende Winkel zu

$
  phi_"passed"_1 = & arctan((X/n) / Y) &
  phi_"passed"_2 = & 180degree - phi_"passed"_1 &
  phi_"passed"_3 = & 180degree + phi_"passed"_1 &
  phi_"passed"_4 = & 360degree - phi_"passed"_1 \
  approx & #correct-angles.at(0).deg() degree &
  approx & #correct-angles.at(1).deg() degree &
  approx & #correct-angles.at(2).deg() degree &
  approx & #correct-angles.at(3).deg() degree \
$

Der Wunschwinkel ist mit den übrigen Vorgaben vereinbar, wenn
$phi_"passend" equiv phi space mod 360 degree$ gilt.

#if wish-angle-correct [
  Die gewünschte Drehung ($#wish-dir.deg() degree$) ist mit der vorgegebenen Reihengröße ($#wish-inline-count$) vereinbar.
] else [
  Die gewünschte Drehung ($#wish-dir.deg() degree$) ist mit der vorgegebenen Reihengröße ($#wish-inline-count$) nicht exakt vereinbar.
  Für eine nahtlose Abbildung muss der Winkel und die Reihengröße angepasst werden.
  #context {
    if query(<flexible-dir>).len() > 0 [
      (Siehe @flexible-dir)
    ] else if query(<flexible-rep>).len() > 0 [
      (Siehe @flexible-rep)
    ]
  }
]

=== Wunschwiederholung Reihengröße $n$

Bei festgelegtem Winkel ($#wish-dir.deg() degree$) ergibt sich die geometrisch passende Reihenzahl zu

$
  n_"passend"
  = X times abs(tan(phi)) / Y
  = #correct-inline-count
$

Eine ganzzahlige Reihenzahl ist für eine saubere Wiederholung erforderlich.

#if angle-can-even-be-clean [
  Die berechnete Reihenzahl liegt hinreichend nahe an einer ganzen Zahl (IEEE float).
  Die passende ganzzahlige Reihenzahl ist
  $round(n_"passend") = #calc.round(correct-inline-count)$.
  #context {
    if query(<flexible-dir>).len() > 0 [
      (Siehe @flexible-dir)
    ] else if query(<flexible-rep>).len() > 0 [
      (Siehe @flexible-rep)
    ]
  }
] else [
  Die berechnete Reihenzahl ist nicht ganzzahlig.
  Bei festgehaltenem Winkel lässt sich daher keine exakt passende ganzzahlige
  Reihenzahl für das äußere Rechteck erreichen.
]


#if inline-count-is-flexible and angle-can-even-be-clean and not wish-inline-count-correct {
  [
    == Flexible Wunschwiederholung <flexible-rep>
    #{ wish-inline-count = calc.round(correct-inline-count) }
    Die neue Wiederholungsanzahl $n$ ist jetzt $#wish-inline-count$
  ]
} else if angle-is-flexible and not wish-angle-correct {
  [
    == Flexibler Winkel <flexible-dir>

    #{ wish-dir = correct-angles.sorted(by: (l, r) => l - wish-dir > r - wish-dir).first() }

    Der neue Drehwinkel $phi$ ist ab jetzt $#wish-dir.deg() degree$.
  ]
} else {
  [
    == Schicht im Schacht
    Ohne Kompromisse werden zukünftige Rechnung nicht funktionieren.
  ]
}

== AspectRatio

== UVs

= Resultat
