// Slides with Touying, diagrams with Fletcher.
#import "@preview/touying:0.8.0": *
#import "@preview/fletcher:0.5.8": diagram, edge, node

#set cite(style: "alphanumeric")
#let list-spacing = 1.2em
#set enum(spacing: list-spacing)
#set list(spacing: list-spacing)

#show "Diffie-Hellman": [Diffie--Hellman]
#show "Fujisaki-Okamoto": [Fujisaki--Okamoto]

#show link: set text(blue)

#import themes.simple: *

#show: simple-theme.with(
  color: blue,

  header: [],
  footer-right: [],
  // config-common(handout: true),
)
#let author-list(authors, affiliations, width: 100%, author-spacing: 0em) = align(center)[
  #show: block.with(width: width)
  #let show-labels = affiliations.len() > 1
  #let keys = affiliations.keys()
  // label -> displayed number (1-based, in order of the affiliations dictionary)
  #let aff-number(key) = {
    let i = keys.position(k => k == key)
    assert(i != none, message: "unknown affiliation label: " + key)
    str(i + 1)
  }

  #(
    authors
      .map(a => {
        let name = if a.at("presenting", default: false) {
          strong(a.name)
        } else {
          a.name
        }
        let label = if show-labels { super(a.affs.map(aff-number).join(",")) }

        box(name + label)
      })
      .join([, #h(author-spacing)])
  )

  #v(0.6em)
  #text(size: 0.7em)[
    #for (key, affiliation) in affiliations [
      #if show-labels [#super(aff-number(key))#h(0.2em)]#affiliation
      #linebreak()
    ]
  ]
]


#title-slide[
  #text(
    36pt,
    weight: "extrabold",
  )[On the Security of KEM Combiners \ Beyond the Strongest Component ]

  #author-list(
    (
      (name: [Yu-Hsuan Huang], affs: ("mpi",)),
      (name: [Jonas Janneck], affs: ("uw",)),
      (name: [Eike Kiltz], affs: ("mpi", "rub")),
      (name: [Krzysztof Pietrzak], affs: ("ista",)),
      (name: [Emiel Wiedijk], affs: ("rub",), presenting: true),
    ),
    (
      mpi: [Max Planck Institute for Security and Privacy],
      uw: [University of Waterloo],
      rub: [Ruhr University Bochum],
      ista: [Institute of Science and Technology Austria],
    ),
    width: 80%,
    author-spacing: 0.5em,
  )
]

// Notation used on several slides; defined up front so slides can be
// reordered freely.
#let PKE = math.sans("PKE")
#let KEM = math.sans("KEM")
#let INDCPA = math.sans("IND-CPA")
#let INDCCA = math.sans("IND-CCA")
#let OWCPA = math.sans("OW-CPA")
// The random oracle of the combiner.
#let HRO = math.sans("H")
// As ordinary symbols, so there is no space before the following hyphen.
#let otensor = math.class("normal", math.times.o)
#let oplus = math.class("normal", math.plus.o)
// Joint games, as in Adv_(tensored(DH, PQ)): built in code, so the spacing
// around the operator does not depend on what is combined.
#let tensored(a, b) = $#a#h(0.12em)#otensor#h(0.12em)#b$
#let xored(a, b) = $#a#h(0.12em)#oplus#h(0.12em)#b$
// Brackets that do not grow with the hats.
#let of(body) = math.lr($bracket.l body bracket.r$, size: 1em)
#let Enc = math.sans("Enc")

#let KGen = math.sans("KGen")
#let Encap = math.sans("Encap")
#let Decap = math.sans("Decap")
#let sk = math.sans("sk")
#let pk = math.sans("pk")

#let Adv = math.sans("Adv")
#let Comb = math.sans("Comb")
// Subscripts for the two component KEMs (multi-letter names, so they are
// looked up in math mode).
#let DH = math.sans("DH")
#let PQ = math.sans("PQ")
// The joint assumption, before the joint games are introduced.
#let joint = $Adv_(DH "and" PQ)$
#let XWing = math.sans("X-Wing")
#let MLKEM = math.sans("ML-KEM")
// The FO transforms (single letters are not looked up in math mode, hence
// the longer names).
#let Ttr = math.sans("T")
#let Utr = math.sans("U")
#let FOtr = math.sans("FO")
// The advantage against Diffie-Hellman in the generic group model.
#let ggm-dh = $q^2 \/ p$
// The X-Wing bound, on the X-Wing and the conclusion slides.
#let xwing-bound = $
  Adv_XWing^INDCCA attach(lt.eq, t: "parallel FO")
  Adv_(tensored(DH, hat(PKE)))^OWCPA
  attach(lt.eq, t: "GGM")
  Adv_(hat(PKE))^OWCPA dot #ggm-dh
$

// The classical guarantee and the hope side by side, for the contrast: light
// fills with a darker border, so the black text stays readable. The sizes are
// set here, so the boxes look the same on every slide.
#let guarantee-box(fill, stroke, title, formula) = block(
  width: 100%,
  height: 4.4em,
  inset: (x: 0.6em, y: 0.6em),
  radius: 6pt,
  fill: fill,
  stroke: 1pt + stroke,
  align(center + top)[
    #text(size: 0.85em, title)
    #text(size: 0.9em, formula)
  ],
)
#let standard-box = guarantee-box.with(rgb("#eef2f7"), rgb("#7f97ad"))
#let hope-box = guarantee-box.with(rgb("#eaf6ec"), rgb("#5f9e6e"))

// A party in a box (its state is private): picture, name and the algorithms
// it runs. Both parties have the same box size. A smaller picture
// (`pic-height`) and a taller box (`box-height`) leave room for more
// algorithms; the defaults are used on all slides but the combiner.
#let party-height = 8.2em
#let party(
  pos,
  file,
  name,
  label,
  algorithms,
  pic-height: 4em,
  box-height: party-height,
) = node(
  pos,
  // Top-aligned, so the pictures and names line up in both boxes.
  box(
    height: box-height - 1em, // minus the insets
    align(top + center, stack(
      dir: ttb,
      spacing: 0.5em,
      image(file, height: pic-height),
      text(size: 0.75em)[#label \ #text(size: 0.9em, algorithms)],
    )),
  ),
  name: name,
  width: 9em,
  height: box-height,
  inset: 0.5em,
  stroke: 1pt,
  corner-radius: 4pt,
)

// Alice sends the public key, Bob answers with the ciphertext.
// Eve listens in on the channel from outside the (private) boxes.
// `alice` and `bob` are the algorithms each party runs; `pk-label` and
// `c-label` label the arrows. The footprint does not depend on the content,
// so slides using this picture line up exactly.
#let kem-diagram(
  alice,
  bob,
  pk-label,
  c-label,
  pic-height: 4em,
  box-height: party-height,
) = diagram(
  spacing: (3.5cm, 0cm),
  edge-stroke: 1pt,
  party(
    (0, 0),
    "images/alice.png",
    <alice>,
    [Alice],
    alice,
    pic-height: pic-height,
    box-height: box-height,
  ),
  party(
    (2, 0),
    "images/bob.png",
    <bob>,
    [Bob],
    bob,
    pic-height: pic-height,
    box-height: box-height,
  ),
  // Positive shifts: the public key goes on top, the ciphertext below it.
  // Both labels sit above their arrow (for a leftward arrow, that is "right").
  // With `none` for both labels, no arrows are drawn.
  ..if pk-label != none or c-label != none {
    (
      edge(
        <alice>,
        <bob>,
        "-|>",
        label: text(size: 0.8em, pk-label),
        shift: 0.8em,
        label-side: left,
        label-sep: 0.1em,
      ),
      edge(
        <bob>,
        <alice>,
        "-|>",
        label: text(size: 0.8em, c-label),
        shift: 0.8em,
        label-side: right,
        label-sep: 0.1em,
      ),
    )
  },
  node(
    (1, 0.55),
    stack(
      dir: ttb,
      spacing: 0.3em,
      image("images/eve.png", height: 2em),
      text(size: 0.75em)[Eve],
    ),
    name: <eve>,
    inset: 0pt,
  ),
)

// A comic speech bubble with a tail pointing up, 4.5em from its left (or
// right) edge: under the middle of a party's box. The ellipse is drawn over the
// base of the tail, so the outline is seamless.
#let speech-bubble(body, tail: left) = context {
  let shape = ellipse(
    inset: (x: 1em, y: 0.4em),
    fill: white,
    stroke: 1pt,
    align(center, body),
  )
  let tail-x = if tail == left { 4.5em } else { measure(shape).width - 4.5em }
  stack(
    dir: ttb,
    spacing: -0.8em,
    pad(left: tail-x - 0.8em, polygon(
      fill: white,
      stroke: 1pt,
      (0.8em, 0em),
      (0em, 1.6em),
      (1.6em, 1.6em),
    )),
    shape,
  )
}

// The picture, centred. With `bubble`, a speech bubble for Alice (or Bob, with
// `bubble-side: right`) is drawn below the picture without taking up space, so
// nothing moves between slides that use `kem-picture`.
// With `title`, the name of the KEM is shown between the two boxes.
#let kem-picture(title: none, bubble: none, bubble-side: left, ..args) = context {
  let pic = kem-diagram(..args)
  let size = measure(pic)
  let shape = if bubble != none { speech-bubble(bubble, tail: bubble-side) }
  let dx = if bubble-side == left { 0pt } else {
    size.width - measure(shape).width
  }
  align(center, box(width: size.width, height: size.height, {
    pic
    place(top + center, dy: 0.3em, title)
    place(top + left, dx: dx, dy: party-height + 0.1em, shape)
  }))
}

#let generic-kem-args = (
  [$(pk, sk) <- KGen()$ \ $k := Decap(sk, c)$],
  [$(k, c) <- Encap(pk)$],
  $pk$,
  $c$,
)
#let generic-kem-picture = kem-picture(..generic-kem-args)

// Diffie-Hellman: pk = X = g^x, c = Y = g^y, k = g^(x y).
#let dh-kem-args = (
  [$x <- ZZ_p$, $X := g^x$ \ $k := Y^x$],
  [$y <- ZZ_p$, $Y := g^y$ \ $k := X^y$],
  $X$,
  $Y$,
)
#let dh-kem-picture = kem-picture(..dh-kem-args)

// ML-KEM (lattice-based): the algorithms are the generic ones, the name of the
// KEM is shown as a title between the boxes.
#let mlkem-picture(..args) = kem-picture(
  title: [*ML-KEM*],
  ..args,
  ..generic-kem-args,
)

// Helpers for the commented-out slide "Joint security games" below.
// One game: what the challenger does, what it sends, and what it expects back.
#let pke-game(name, m, c, space, enc, key, answer) = (
  body: [
    *#name* \
    $#m <- #space$ \
    $#c <- #enc;(#key, #m)$
  ],
  send: $#key, #c$,
  receive: answer,
)
// Two games, played by a single adversary.
#let tensor-game(top, bottom) = {
  let row(i, y, game) = {
    let C = label("game" + str(i))
    let A = label("adv" + str(i))
    (
      node(
        (0, y),
        text(size: 0.75em, game.body),
        name: C,
        width: 11em,
        height: 4.4em,
        stroke: 1pt,
        corner-radius: 4pt,
      ),
      // Invisible end point of the arrows, inside the adversary's box.
      node((1, y), none, name: A, width: 6em, height: 4.4em, stroke: none),
      edge(
        C,
        A,
        "-|>",
        text(size: 0.8em, game.send),
        shift: 0.7em,
        label-side: left,
        label-sep: 0.1em,
      ),
      // No answer arrow if the game expects nothing back from this box.
      ..if game.receive != none {
        (
          edge(
            A,
            C,
            "-|>",
            text(size: 0.8em, game.receive),
            shift: 0.7em,
            label-side: left,
            label-sep: 0.1em,
          ),
        )
      },
    )
  }
  diagram(
    spacing: (8em, 0.8em),
    edge-stroke: 1pt,
    ..row(1, 0, top),
    ..row(2, 1, bottom),
    // One adversary for both games.
    node(
      enclose: (<adv1>, <adv2>),
      inset: 0pt,
      stroke: 1pt,
      corner-radius: 4pt,
    ),
    node((1, 0.5), image("images/eve.png", height: 4em), stroke: none),
  )
}

== Context

// The KEM algorithms and messages appear only once the KEM is defined.
#alternatives(
  kem-picture([], [], none, none),
  generic-kem-picture,
)

- *Goal*: Alice and Bob want to establish a shared key $k$ #pause
- *Tool*: Key Encapsulation Mechanism (KEM) $= (KGen, Encap, Decap)$

== Classical cryptography: Diffie-Hellman

// The title does not give away the answer to the question in the first step.
// Same picture as before; it becomes concrete in the second step. In the third
// step Alice speaks up, in the space where the bullets were.
// The alternatives take the space of the largest one, so nothing moves.
#alternatives-match(
  (
    "1": [
      #generic-kem-picture
      - *Question*: Which KEM should Alice and Bob use?
    ],
    "2": [
      #dh-kem-picture
      - *Question*: Which KEM should Alice and Bob use?
      - *Diffie-Hellman (DH)*: $g$ generates a cyclic group $GG$ of prime order $p$
    ],
    "3": kem-picture(..dh-kem-args, bubble: [But what about \ quantum computers?]),
  ),
  position: top + left,
)

== Post-quantum cryptography

// Same structure as the previous slide; this time Bob speaks up.
#alternatives-match(
  (
    "1": [
      #generic-kem-picture
      - *Post-quantum cryptography*: believed to resist quantum computers
    ],
    "2": [
      #mlkem-picture()
      - *Post-quantum cryptography*: believed to resist quantum computers
      - *ML-KEM*: NIST-standardized lattice-based KEM
    ],
    "3": mlkem-picture(
      bubble: [But what if the lattice assumptions \ are weaker than we think?],
      bubble-side: right,
    ),
  ),
  position: top + left,
)

== KEM combiners: use both!

// The combiner runs both KEMs and hashes both keys (and ciphertexts).
#let combiner-args = (
  [
    $(pk_1, sk_1) <- KGen_1()$ \
    $(pk_2, sk_2) <- KGen_2()$ \
    $k_1 := Decap_1(sk_1, c_1)$ \
    $k_2 := Decap_2(sk_2, c_2)$ \
    $k := HRO(k_1, k_2, c_1, c_2)$
  ],
  [
    $(k_1, c_1) <- Encap_1(pk_1)$ \
    $(k_2, c_2) <- Encap_2(pk_2)$ \
    $k := HRO(k_1, k_2, c_1, c_2)$
  ],
  $(pk_1, pk_2)$,
  $(c_1, c_2)$,
)

// Smaller pictures and taller boxes, so all algorithms fit.
#kem-picture(..combiner-args, pic-height: 3em, box-height: 10em)


- *Combiner*: run both KEMs @PKC:GiaHeuPoe18, security "best of both worlds"!

== Formalization of combiners: "best of both worlds"

- *Combiner*: $Comb$, built from the two KEMs $KEM_1$ and $KEM_2$
// - *Advantage* $Adv_KEM$: how well an efficient adversary can break KEM

// The classical guarantee and the hope side by side, for the contrast.
#grid(
  columns: (1fr, 1fr),
  column-gutter: 1em,
  align: center,
  uncover("2-", standard-box(
    [*Standard*: strongest component],
    $ Adv_Comb lt.eq min {Adv_(KEM_1), Adv_(KEM_2)} $,
  )),
  uncover("3-", hope-box(
    [*Hope*: both components],
    $ Adv_Comb lt.eq Adv_(KEM_1) dot Adv_(KEM_2) $,
  )),
)

#uncover("4-")[
  - *Barrier*: if $KEM_1 = KEM_2$ this would be hardness amplification
    - Hard: known impossibility results @TCC:DJMW12
]

// == Two post-quantum KEMs

// #let pq-combiner-args = (
//   [$(pk_1, sk_1), (pk_2, sk_2)$ \ $<- KGen()$],
//   [$(k_1, c_1), (k_2, c_2)$ \ $<- Encap(pk_1, pk_2)$],
//   $(pk_1, pk_2)$,
//   $(c_1, c_2)$,
// )

// #alternatives-match(
//   (
//     "1": kem-picture(
//       ..combiner-args,
//       bubble: [But against quantum computers, \ we only have ML-KEM!],
//     ),
//     "2-": [
//       #kem-picture(..pq-combiner-args)
//       - *Idea*: combine post-quantum KEMs with _different_ assumptions
//       - *Example*: ML-KEM (lattices) + HQC (codes)
//     ],
//   ),
//   position: top + left,
// )

== Our approach: joint security assumption

// Same layout as the previous slide: the KEMs are replaced by their assumptions.
- *KEM security*: security proof based on a hardness assumption $ Adv_(KEM_1) lt.eq Adv_DH, quad Adv_(KEM_2) lt.eq Adv_PQ $

#grid(
  columns: (1fr, 1fr),
  column-gutter: 1em,
  align: center,
  standard-box(
    [*Standard*: one assumption],
    $ Adv_Comb lt.eq min {Adv_DH, Adv_PQ} $,
  ),
  uncover("2-", hope-box(
    [*Our goal*: joint assumption],
    $ Adv_Comb lt.eq joint $,
  )),
)

#uncover("3-")[
  - *Heuristically*: $joint approx Adv_DH dot Adv_PQ$
]

== Difficulties with black-box KEMs

- *Challenge*: KEMs should have $INDCCA$ security:
  - Each KEM simulates $Decap$ in its own proof. #pause
  - No generic way to combine them.  #pause
- *Fujisaki-Okamoto (FO)*: construction for $INDCCA$ @C:FujOka99 @TCC:HofHovKil17
  - Analyze KEMs built from the FO transform.
  - Used by practically all post-quantum KEMs, e.g. ML-KEM and HQC #pause
- *Construction unchanged*: only the _proof_ uses the FO structure


== The Fujisaki-Okamoto (FO) transform

// Step 1: FO as a black box. Step 2: its two steps T and U (HHK, TCC '17).
// Both pictures have three columns, so nothing moves between the steps.
#let fo-scheme(x, top, bottom) = node(
  (x, 0),
  [#top \ #text(size: 0.8em, bottom)],
  width: 7.5em,
  height: 4em,
  stroke: 1pt,
  corner-radius: 4pt,
)
// An arrow labelled with the name of the transform; an optional quick note
// (what the transform does) goes below the arrow, as an invisible second edge.
#let fo-step(from, to, label, note: none) = (
  edge(
    (from, 0),
    (to, 0),
    "=>",
    label: text(size: 0.8em, label),
    label-side: left,
    label-sep: 0.3em,
  ),
  ..if note != none {
    (
      edge(
        (from, 0),
        (to, 0),
        stroke: none,
        label: text(size: 0.6em, fill: luma(90), note),
        label-side: right,
        label-sep: 0.4em,
      ),
    )
  },
)
#let fo-pipeline(split) = diagram(
  spacing: 4em,
  edge-stroke: 0.8pt,
  fo-scheme(0, $PKE$, $INDCPA$),
  if split {
    fo-scheme(1, $hat(PKE)$, [$OWCPA$ \ deterministic])
  } else {
    node((1, 0), none, width: 7.5em, height: 4em)
  },
  fo-scheme(2, $KEM$, $INDCCA$),
  ..if split {
    (
      ..fo-step(0, 1, $Ttr$, note: [derandomize]),
      ..fo-step(1, 2, $Utr$, note: [hash]),
    )
  } else {
    fo-step(0, 2, $FOtr$)
  },
)

#v(1fr)

#align(center, alternatives(fo-pipeline(false), fo-pipeline(true)))

#v(1fr)

#uncover("3-")[
  - *Key idea*: relate the security of $Comb$ to the _joint_ security of
    the underlying PKEs
]

#v(1fr)

== Our contributions

- *Framework*: combined key $k$ is a hash of both KEM keys and (some~of) the
  ciphertexts
  - Generalizes @PKC:GiaHeuPoe18; covers X-Wing (DH + ML-KEM) @CiC:BCDKSV24
    and StarHunters @Z:COSS26 #pause
- *FO + FO* (e.g. ML-KEM + HQC): $INDCCA$ security of $Comb$ from the _joint_ security of the
  underlying PKEs #pause
- *FO + DH*: breaking X-Wing requires breaking the underlying lattice PKE _and_
  Diffie-Hellman

== Joint security: search vs. decision games

- *Search* ($OWCPA$): Eve must _output_ something, e.g. the decrypted message
  - Joint version $otensor$: output _both_ solutions #pause
- *Decision* ($INDCPA$): Eve must distinguish and return a single _bit_
  - Joint version $oplus$: guess the _XOR_ of both bits #pause
  - Independent guesses: advantages multiply
  - Knowing only one of the bits gives no advantage

// == Joint security games

// TODO: suggests things are happening sequentially

// // Step 1: joint one-wayness (search: solve both). Step 2: joint
// // indistinguishability (decision: guess the XOR of both bits). Eve answers the
// // decision game with a single bit, so there are no answer arrows.
// #let ind-game(i) = {
//   let b = $b_#i$
//   (
//     body: [
//       *$PKE_#i$* \
//       $#b <- {0, 1}$ \
//       $c_#i^* <- Enc_#i (pk_#i, m_#b)$
//     ],
//     send: $pk_#i, c_#i^*$,
//     receive: none,
//   )
// }
// #let ow-game(i) = pke-game(
//   $PKE_#i$,
//   $m_#i^*$,
//   $c_#i^*$,
//   $cal(M)_#i$,
//   $Enc_#i$,
//   $pk_#i$,
//   $m_#i$,
// )

// #align(center, alternatives(
//   tensor-game(ow-game(1), ow-game(2)),
//   tensor-game(ind-game(1), ind-game(2)),
// ))

// #align(center, alternatives(
//   [$otensor"-"OWCPA$: *Win* if $m_1 = m_1^*$ _and_ $m_2 = m_2^*$],
//   [$oplus"-"INDCPA$: Eve outputs one bit $b'$, *win* if $b' = b_1 xor b_2$],
// ))

== Parallel FO transform

// After Figure 1 of the paper. HHK = Hofheinz, Hövelmanns, Kiltz.
#let overview = {
  let step(from, to, label) = edge(
    from,
    to,
    "=>",
    label: text(size: 0.75em, label),
    label-side: left,
  )
  diagram(
    spacing: (3em, 1.2em),
    node-inset: 0.4em,
    edge-stroke: 0.8pt,
    node((0, 0), [*FO transform* @TCC:HofHovKil17]),
    node((0, 1), $INDCPA#of(PKE)$),
    node((0, 2), $OWCPA#of($hat(PKE)$)$),
    node((0, 3), $INDCCA#of(KEM)$),
    step((0, 1), (0, 2), Ttr),
    step((0, 2), (0, 3), Utr),
    node((1, 0), [*Our parallel FO transform*]),
    node((1, 1), $oplus"-"INDCPA#of($PKE_1, PKE_2$)$),
    node((1, 2), $otensor"-"OWCPA#of($hat(PKE)_1, hat(PKE)_2$)$),
    node((1, 3), $INDCCA#of($Comb#of($KEM_1, KEM_2$)$)$),
    step((1, 1), (1, 2), [parallel $Ttr$]),
    step((1, 2), (1, 3), [parallel $Utr$]),
  )
}

#align(center, text(size: 0.8em, overview))

#pause
- *Difficulty*: FO proofs abort once Eve queries the challenge message
  - Eve queries only _one_ component: we cannot abort!

== X-Wing: FO + DH

- *X-Wing*: Diffie-Hellman + ML-KEM, but DH is _not_ FO-based #pause
- *Observation*: hashing the DH key is similar to the $Utr$ transform
  $ XWing approx Comb[Utr[DH], MLKEM] $ #pause
- *Same proof*: $INDCCA$ security of X-Wing from the _joint_ assumption,
  with $hat(PKE)$ the lattice PKE inside ML-KEM
$
  Adv_XWing^INDCCA attach(lt.eq, t: "parallel FO")
  Adv_(tensored(DH, hat(PKE)))^OWCPA
$

== The generic group model: product bound

- *Product bound for X-Wing*: proof in an idealized model #pause
- *Generic group model (GGM)*: group elements are random encodings, group operation through an oracle @EC:Shoup97 #pause
// Theorem 2 of the paper.
- *Theorem*: for _any_ computational search problem $Pi$ and Eve making $q$
  group queries
  $
    Adv_(tensored(DH, Pi)) lt.eq
    Adv_Pi dot underbrace(#ggm-dh, Adv_DH)
  $

== Proof idea: statistical meets computational

- *Generic approach*: run Eve $approx 1 \/ (Adv_DH dot Adv_Pi)$ times until
  she breaks _both_ (the event $S_DH and S_Pi$) #pause
- *GGM approach*: reduction $cal(B)$ simulates the GGM
  such that Eve solves DH ($S_DH$): her view is a real run _conditioned_ on solving DH
  $
    Adv_(tensored(DH, Pi)) = Pr[S_DH and S_Pi] & = underbrace(Pr[S_DH], lt.eq Adv_DH)
                                                 dot underbrace(Pr[S_Pi | S_DH], = Pr[cal(B) "solves" Pi] lt.eq Adv_Pi) \
                                               & lt.eq Adv_DH dot Adv_Pi
  $
- *Efficient*: $cal(B)$ runs Eve only once: (almost) no loss in running time!

// == Hardness of Diffie-Hellman in GGM

// - *Generic group*: Eve only sees random labels for group elements #pause
// - *Known form*: Eve's labels represent $g^(alpha + beta x)$, $alpha, beta$ known,
//   $x$ the secret #pause
// - *Collision*: same label for two different representations: solve for $x$
//   - Without a collision, Eve learns _almost_ nothing about $x$ #pause
// - *Statistical*: $q$ queries give $approx q^2$ collision opportunities
//   $ Adv_DH lt.eq #ggm-dh $

== Application to X-Wing

- Let $Pi :=$ one-wayness of $hat(PKE)$, the underlying lattice PKE #pause
- *GGM hardness of X-Wing*: for $q$ GGM queries
  #xwing-bound

== Conclusion: security _beyond_ the strongest component

- *FO + FO*, e.g. two post-quantum KEMs: _joint_ assumption
  $
    Adv_Comb^INDCCA lt.eq
    Adv_(xored(PKE_1, PKE_2))^INDCPA
  $ #pause
- *FO + DH*, e.g. X-Wing: the hoped-for _product_ bound (GGM)
  #xwing-bound #pause


#align(center)[*Thank you for your attention!*]

== Bibliography
#text(size: 0.5em, columns(2, gutter: 1.5em, bibliography("combiners.bib", title: none)))
