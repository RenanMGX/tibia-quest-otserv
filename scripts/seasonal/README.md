# Layout sazonal por cidade

`server/data/lib/seasonal_layouts.lua` é GERADO a partir do mapa real (`map1.otbm`). Para regenerar
(ex.: depois de editar o mapa), rode nesta ordem a partir desta pasta:

```
python extract_tiles.py      # le o OTBM e salva city_tiles.pkl (~1 min)
python analyze.py Thais      # gera items_meta.pkl (nomes/tipos do items.xml)
python otb_meta.py           # gera otb_meta.pkl (flags do items.otb)
python generate_layouts.py   # escreve server/data/lib/seasonal_layouts.lua
```

Os `.pkl` são intermediários e não são versionados. O estilo de cada cidade (árvores, bonecos de neve,
presentes, neve no chão, etc.) fica no dicionário `CFG` de `generate_layouts.py`.
