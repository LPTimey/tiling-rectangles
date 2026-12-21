
#let width-outer = 237.8
#let height-outer = 50
#let wish-dir = 315deg
#let wish-stack-count = 1
#let wish-inline-count = 6

= Vorgaben

#pad(left: 2em)[
  Gesamtbreite: $X = #width-outer "mm"$

  Gesamthöhe: $Y = #height-outer "mm"$

  Gewünschte Stapelgröße: $m = #wish-stack-count$

  Gewünschte Reihengröße: $n = #wish-inline-count$

  Gewünschte Texturorientierung: $phi = #wish-dir.deg() degree$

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

= Calc

== Everything is #strike()[Awesome] Correct?

== Flexible Angle

#let correct_angle = calc.atan((width-outer / wish-inline-count) / height-outer)
#let correct_angles = (correct_angle, 360deg - correct_angle, 180deg + correct_angle, 180deg - correct_angle)



== Flexible Repetitions
