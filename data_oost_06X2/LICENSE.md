# Flevo Lacus · Urk map database

© [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
The derived map database in this directory is available under the
[Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/).
The underlying BAG footprints come from [Kadaster via PDOK](https://api.pdok.nl/kadaster/bag/ogc/v2)
and are marked [Public Domain Mark 1.0](https://creativecommons.org/publicdomain/mark/1.0/).

The five Base64 files plus [manifest.json](manifest.json) are the complete
offline database for this map layer. The manifest contains checksums and source
receipts. Features were selected, simplified and encoded as local coordinates.

| File | Contents |
|---|---|
| kern.b64 | BAG building shapes in and around central Urk |
| panden.b64 | Eastern building outlines from OpenStreetMap |
| groen.b64 | Grass, sports areas, woodland and scrub from OpenStreetMap |
| wegen.b64 | Existing roads and cycle paths from OpenStreetMap |
| later.b64 | Road sections under construction or proposed in OpenStreetMap |

The [Oude Straat trace](../data_urk_alignment/manifest.json) is a separate,
generalised OpenStreetMap line. The [decoder](../tools/decode_oost.py)
extracts that line and all five map files using the
[terrain grid definition](../data_terrain_05J/manifest.json).
See [the processing notes](../design/Oost_06X2.md) for the data selection
and optional WGS84 GeoJSON export. No address, account or API key is required.

The detailed roof model is an alternative view with its own terms.
[© 3DBAG by tudelft3d and 3DGI](https://docs.3dbag.nl/en/copyright/),
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
It is stored outside this database. The viewer suppresses the OpenStreetMap
buildings when the separate roof model is displayed.
