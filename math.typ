#set document(
  author: "Tim Ruland",
  date: datetime.today(),
  title: "Seamlessly Tiling transformed Rect in AxisAligned Rect",
)

#set page(
  width: auto,
  height: auto,
  margin: 15mm,
)

#import "@preview/cetz:0.5.3" as cetz

// Gegeben
#let angle = 315deg
#let width_O = 238.7
#let height_O = 50
#let A = (0, 0)
#let B = (0, height_O)
#let C = (width_O, height_O)
#let D = (width_O, 0)

// Definiert
#let original_size = 1mm;
#let drawn_size = 1mm;
#let drawing_scale = original_size / drawn_size;

#let width_repeat = 1;
#let height_repeat = 6;

#let cot(x) = 1 / calc.tan(x)
#let sign(x) = if x < 0 { -1 } else if x > 0 { 1 } else { 0 }
#let lineLen((x_1, y_1), (x_2, y_2)) = {
  calc.sqrt(calc.pow((x_1 - x_2), 2) + calc.pow((y_1 - y_2), 2))
}
#let parLineDist(((x_1, y_1), (x_2, y_2)), ((x_3, y_3), (x_4, y_4))) = {
  let dx = x_2 - x_1
  let dy = y_2 - y_1

  let vx = x_3 - x_1
  let vy = y_3 - y_1

  let cross = dx * vy - dy * vx

  return calc.abs(cross) / calc.sqrt(dx * dx + dy * dy)
}

#let hilfslinien-farbe = oklch(85%, 0.075, 200deg);

// Berechnet
#let offset_width = width_O / height_repeat;
#let offset_height = height_O / height_repeat;

#let hilfslinien_anzahl = calc.floor(width_O / offset_width) + 2;
#let hilfslinien = {
  range(hilfslinien_anzahl).map(iter => {
    let S = (
      B.at(0) + offset_width * (iter - 2),
      B.at(1),
    )
    let P = (
      height_O * calc.abs(cot(angle)) + offset_width * (iter - 2),
      height_O * (0.5 + 0.5 * sign(cot(angle))),
    )
    (iter: iter, StartPunkt: S, EndPunkt: P)
  })
}

#let (width_I, height_I) = {
  let s0 = hilfslinien.at(0).StartPunkt
  let p0 = hilfslinien.at(0).EndPunkt
  let s1 = hilfslinien.at(1).StartPunkt
  let p1 = hilfslinien.at(1).EndPunkt

  let width_I = lineLen(s0, p0) / width_repeat
  let height_I = parLineDist((s0, p0), (s1, p1))

  (width_I, height_I)
}

#let E = (0, 0);
#let F = (0, height_I);
#let G = (width_I, height_I);
#let H = (width_I, 0);



= Mathematical Definitions

Gegeben:
#pad(left: 2em)[
  Drehwinkel $phi & = #angle.deg() degree$

  Äußeres Rechteck $O & = rect.stroked.h A B C D$

  Breite von $O$ $w_O & = #width_O "mm"$

  Höhe von $O$ $h_O & = #height_O "mm"$

  Punkt $A = (0 | 0)$

  Punkt $B = (0 | h_O)$

  Punkt $C = (w_O | h_O)$

  Punkt $D = (w_O | 0)$
]

Nutzer definiert:
#pad(left: 2em)[
  Zeichnungsskala $#original_size.mm()"mm" : #drawn_size.mm()"mm"$

  Horizontale Wiederholungsanzahl $n_"horizontal" = #width_repeat$

  Vertikale Wiederholungsanzahl $n_"vertical" = #height_repeat$
]

Gesucht:
#pad(left: 2em)[
  Content Rechteck $I$

  Tiling-verhalten:
  - Transformierte Rechtecke $I'_i$
  - UV Map $O arrow I$
]

#pagebreak(weak: true)

= Geometrical Representation

#figure(
  cetz.canvas(length: (1 / drawing_scale) * 1mm, {
    import cetz.draw: *

    set-style(
      content: (padding: 2pt),
    )

    // Rectangle O
    rect(A, C, stroke: 1pt + black, name: "O")

    // Labels
    content(A, [$A$], anchor: "north-east")
    content(B, [$B$], anchor: "south-east")
    content(C, [$C$], anchor: "south-west")
    content(D, [$D$], anchor: "north-west")

    // Dimensions
    line((-10, 0), (-10, height_O), stroke: 0.5pt)
    content((-14, height_O / 2), [$h_O$], anchor: "east")

    line((0, -10), (width_O, -10), stroke: 0.5pt)
    content((width_O / 2, -14), [$w_O$], anchor: "north")

    // hilfslinien
    for hilfslinie in hilfslinien {
      line(hilfslinie.StartPunkt, hilfslinie.EndPunkt, stroke: hilfslinien-farbe.transparentize(50%))
      if hilfslinie.iter == 0 {
        content(
          hilfslinie.EndPunkt,
          text(fill: hilfslinien-farbe.darken(50%))[$\ P_0,P_#(hilfslinien_anzahl - 2)$],
          anchor: "north",
        )
      } else if hilfslinie.iter == 1 {
        content(
          hilfslinie.EndPunkt,
          text(fill: hilfslinien-farbe.darken(50%))[$\ P_1,P_#(hilfslinien_anzahl - 1)$],
          anchor: "north",
        )
      } else if hilfslinie.iter == hilfslinien_anzahl - 2 {
        content(
          hilfslinie.EndPunkt,
          text(fill: hilfslinien-farbe.darken(50%))[$\ P_0,P_#(hilfslinien_anzahl - 2)$],
          anchor: "north",
        )
      } else if hilfslinie.iter == hilfslinien_anzahl - 1 {
        content(
          hilfslinie.EndPunkt,
          text(fill: hilfslinien-farbe.darken(50%))[$\ P_1,P_#(hilfslinien_anzahl - 1)$],
          anchor: "north",
        )
      } else {
        content(
          hilfslinie.EndPunkt,
          text(fill: hilfslinien-farbe.darken(50%))[$\ P_#hilfslinie.iter$],
          anchor: "north-west",
        )
      }
      if hilfslinie.iter == 3 {
        cetz.angle.angle(
          hilfslinie.StartPunkt,
          C,
          hilfslinie.EndPunkt,
          label: text(hilfslinien-farbe.darken(50%), $phi$),
          radius: 5,
          fill: hilfslinien-farbe.transparentize(75%),
          stroke: hilfslinien-farbe.transparentize(50%),
        )
      }
    }

    // I
    rect(
      E,
      G,
      stroke: 1pt + yellow.transparentize(50%),
      fill: yellow.transparentize(90%),
      name: "I",
      rotate: 45deg,
    )
    content((width_I / 2, height_I / 2), text(fill: yellow.darken(50%), $I$))

    // I'
    for hilfslinie in hilfslinien {
      let i_number = hilfslinie.iter
      let transparency = (fill: blue.transparentize(96%), stroke: blue.transparentize(80%))

      if i_number == hilfslinien_anzahl - 2 {
        i_number = 0
      }
      if i_number == hilfslinien_anzahl - 1 {
        i_number = 1
      }
      if i_number == 2 {
        transparency = (fill: blue.transparentize(90%), stroke: blue.transparentize(25%))
      }
      group({
        set-style(
          content: (padding: 0pt),
        )
        translate(hilfslinie.StartPunkt)
        rotate(angle)
        rect(
          (-0, 0),
          (width_I, height_I),
          stroke: 1pt + transparency.stroke,
          fill: transparency.fill,
        )
        content((width_I / 2, height_I / 2), text(fill: transparency.stroke, $I'_#i_number$))
      })
      group({
        set-style(
          content: (padding: 0pt),
        )
        translate(hilfslinie.EndPunkt)
        rotate(angle)
        rect(
          (-0, 0),
          (width_I, height_I),
          stroke: 1pt + transparency.stroke,
          fill: transparency.fill,
        )
        content((width_I / 2, height_I / 2), text(fill: transparency.stroke, $I'_#i_number$))
      })
    }
  }),
)

= Preparation
Hilfswerte:
#pad(left: 2em)[
  Hilflinien Offset $Delta x = w_O / n_"vertical"$

  Hilfslinien Startpunkte $S_i = (Delta x times (i - 1) | h_0 times (0.5 - 0.5 "sign"("cot"(phi))))$

  Hilfslinien Endpunkte $P_i = (h_O abs("cot"(phi)) times Delta x times i | h_0 times (0.5 + 0.5 "sign"("cot"(phi))))$
]

Inneres Rechteck $I$:
#pad(left: 2em)[
  Inneres Rechteck $I = rect.stroked.h E F G H$

  Breite von $I$ $w_I = abs(overline(S_0 P_0))/n_"horizontal"$

  Höhe von $I$ $h_I = d(overline(S_0 P_0),overline(S_1 P_1))$
]

= Calculation
Inneres Rechteck $I$:
#pad(left: 2em)[
  $w_I = abs(overline(S_0 P_0))/n_"horizontal" = #width_I "mm"$

  $h_I = d(overline(S_0 P_0), overline(S_1 P_1)) = #height_I "mm"$
]

#pagebreak(weak: true)

= UV Map

$I$:
#image(
  "uv_square.svg",
  width: width_I * 1mm,
  height: height_I * 1mm,
  fit: "stretch",
)

$O$:

#let dx = calc.min(..hilfslinien.map(h => h.StartPunkt.at(0)), ..hilfslinien.map(h => h.EndPunkt.at(0))) * 1mm
#let dy = height_I * calc.sin(angle) * 1mm

#box(width: width_O * 1mm, height: height_O * 1mm, clip: true)[
  #place(
    dx: dx,
    dy: dy,
  )[
    #cetz.canvas(
      length: (1 / drawing_scale) * 1mm,
      {
        import cetz.draw: *

        rect(A, C, stroke: 1pt + black)

        for hilfslinie in hilfslinien {
          group({
            set-style(
              content: (padding: 0pt),
            )
            translate(hilfslinie.StartPunkt)
            rotate(angle)
            content(
              A,
              image(
                "uv_square.svg",
                width: width_I * 1mm,
                height: height_I * 1mm,
                fit: "stretch",
              ),
              anchor: "south-west",
              angle: angle,
            )
          })
          group({
            set-style(
              content: (padding: 0pt),
            )
            translate(hilfslinie.EndPunkt)
            rotate(angle)
            content(
              A,
              image(
                "uv_square.svg",
                width: width_I * 1mm,
                height: height_I * 1mm,
                fit: "stretch",
              ),
              anchor: "south-west",
              angle: angle,
            )
          })
        }
      },
    )
  ]
]
