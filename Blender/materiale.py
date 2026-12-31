"""Download only CC0 PBR maps from Poly Haven, on explicit invocation with Python."""
import requests, pathlib
P=pathlib.Path(__file__).parent/'Lut'
P.mkdir(exist_ok=True)
s=requests.Session()
s.headers.update({'User-Agent':'Palmuta-Art/1.0'})
sources=['rough_wood','dark_wooden_planks','clay_plaster','rustic_stone_wall','reed_roof_03','brown_mud_rocks_01','leaves_forest_ground','bark_brown_02','roof_slates_02','wood_table_worn']
if __name__=='__main__':
    for source in sources:
        print(source,flush=True)
        try:
            meta=s.get('https://api.polyhaven.com/files/'+source,timeout=12).json()
            for tag in ['Diffuse','nor_gl']:
                f=P/(source+'_'+tag+'.jpg')
                if f.is_file():continue
                entry=meta[tag]['1k']['jpg']
                a=s.get(entry['url'],timeout=24)
                a.raise_for_status()
                assert len(a.content)==entry['size'] and a.content[:2]==b'\xff\xd8'
                f.write_bytes(a.content)
        except Exception as e: print(e,flush=True)