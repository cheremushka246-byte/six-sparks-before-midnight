def character_sprite(name: str, palette: dict, x: int, y: int, scale: int = 3) -> str:
    """16x20-style crisp-edged SVG sprite for one original character."""
    long_hair = name in {"Таня", "Алина", "Лиля", "Феруза"}
    glasses = name == "Феруза"
    curls = name in {"Аня", "Алина"}
    brunette = name in {"Артём", "Таня", "Феруза"}

    hair_back = (
        f'<rect x="2" y="4" width="12" height="12" fill="{palette["hair"]}"/>'
        if long_hair
        else ""
    )
    curl_marks = (
        '<rect x="2" y="5" width="3" height="3" fill="#C99B66"/>'
        '<rect x="11" y="5" width="3" height="3" fill="#C99B66"/>'
        if curls
        else ""
    )
    glasses_svg = (
        '<rect x="5" y="7" width="3" height="3" fill="#BFD1D6" stroke="#20242A" stroke-width=".7"/>'
        '<rect x="9" y="7" width="3" height="3" fill="#BFD1D6" stroke="#20242A" stroke-width=".7"/>'
        '<rect x="8" y="8" width="1" height=".7" fill="#20242A"/>'
        if glasses
        else ""
    )

    jacket = (
        '<rect x="4" y="12" width="8" height="5" fill="#E8E6DC"/>'
        '<rect x="6" y="12" width="4" height="5" fill="{accent}"/>'
        if name == "Аня"
        else '<rect x="4" y="12" width="8" height="6" fill="{top}"/>'
    ).replace("{accent}", palette["accent"]).replace("{top}", palette["top"])

    return f'''
    <g transform="translate({x} {y}) scale({scale})" shape-rendering="crispEdges">
      <rect x="5" y="18" width="7" height="2" fill="#172019" opacity=".7"/>
      {hair_back}
      <rect x="5" y="3" width="7" height="6" fill="{palette["hair"]}"/>
      {curl_marks}
      <rect x="4" y="6" width="8" height="6" fill="{palette["skin"]}"/>
      <rect x="3" y="8" width="1" height="3" fill="{palette["skin"]}"/>
      <rect x="12" y="8" width="1" height="3" fill="{palette["skin"]}"/>
      <rect x="5" y="7" width="1" height="1" fill="#F4F6F1"/>
      <rect x="10" y="7" width="1" height="1" fill="#F4F6F1"/>
      <rect x="6" y="8" width="1" height="1" fill="{palette["eyes"]}"/>
      <rect x="10" y="8" width="1" height="1" fill="{palette["eyes"]}"/>
      {glasses_svg}
      <rect x="7" y="10" width="3" height="1" fill="#B66F69" opacity=".75"/>
      {jacket}
      <rect x="3" y="13" width="2" height="5" fill="{palette["skin"]}"/>
      <rect x="11" y="13" width="2" height="5" fill="{palette["skin"]}"/>
      <rect x="5" y="17" width="3" height="5" fill="{palette["bottom"]}"/>
      <rect x="9" y="17" width="3" height="5" fill="{palette["bottom"]}"/>
      <rect x="4" y="21" width="4" height="2" fill="#24262A"/>
      <rect x="9" y="21" width="4" height="2" fill="#24262A"/>
      <rect x="4" y="3" width="8" height="2" fill="{palette["hair"]}"/>
      {"<rect x='4' y='4' width='3' height='3' fill='" + palette["hair"] + "'/>" if brunette and name == "Артём" else ""}
    </g>
    '''
