"""Writes lib/data/city_data.dart from GeoNames (CC BY 4.0).

Run from the project root: pip install geonamescache==3.0.2 tzdata && python3 tool/generate_cities.py
"""
import geonamescache,unicodedata,re,sys,datetime as D
from zoneinfo import ZoneInfo
g=geonamescache.GeonamesCache(min_city_population=500)
C="PK IN BD AF LK SA AE QA KW BH OM TR EG JO IQ IR ID MY SG MA DZ TN NG GB US CA AU DE FR".split()
MIN={'PK':0,**{c:15000 for c in 'BD AF LK SA AE QA KW BH OM JO IQ TN MA'.split()}}
KEEP_DIA=set('TR DE FR CA'.split())
RENAME={('PK','Jhang Sadr'):'Jhang',('PK','Attock City'):'Attock',('PK','New Mirpur City'):'Mirpur',('PK','Khairpur Mir’s'):'Khairpur',('PK','Wah Cantt'):'Wah Cantt',('PK','Phool Nagar'):'Phool Nagar',('PK','Nowshera Kalan'):'Nowshera',('PK','Hazro City'):'Hazro',('PK','Lakki'):'Lakki Marwat',('PK','Daska Kalan'):'Daska',('PK','Kambar'):'Qambar',('PK','Bat Khela'):'Batkhela',('PK','Chuhar Kana'):'Farooqabad'}
DROP={('PK','Arif Wala'),('PK','Khairpur'),('PK','Malakwal City'),('PK','Karachi University Employees Co-operative Housing Society'),('PK','Pakistan Employees Cooperative Housing Society')}
PICK={'Sahiwal':(30.666,73.102),'Bahawalnagar':(29.998,73.253),'Alipur':(29.382,70.911),'Kamra':(33.855,72.394)}
EXTRA={('PK','Mingora'):'Swat',('PK','Karimabad'):'Hunza',('PK','Miran Shah'):'North Waziristan',('PK','Wana'):'South Waziristan',('PK','Parachinar'):'Kurram',('PK','Khar'):'Bajaur',('PK','Timargara'):'Timergara Lower Dir',('PK','Batkhela'):'Malakand'}
def fold(s):
  s=s.replace('’','').replace('‘','').replace("'",'').replace('ı','i').replace('ß','ss').replace('Ø','O')
  return ''.join(c for c in unicodedata.normalize('NFKD',s) if not unicodedata.combining(c))
def ar(s):
  s=s.replace('ي','ی').replace('ى','ی').replace('ك','ک').replace('ه','ہ').replace('ھ','ہ').replace('ة','ہ').replace('أ','ا').replace('إ','ا')
  return ''.join(c for c in s if not unicodedata.combining(c) and c!='\u200c')
def off(tz):
  z=ZoneInfo(tz);o={D.datetime(2027,1,1,12,tzinfo=z).replace(tzinfo=z).utcoffset()}
  for i in range(0,365,5): o.add((D.datetime(2027,1,1,12)+D.timedelta(i)).replace(tzinfo=z).utcoffset())
  return '' if len(o)>1 else f"{o.pop().total_seconds()/3600:g}"
out={};allc=list(g.get_cities().values())
for cc in C:
  best={}
  for c in allc:
    if c['countrycode']!=cc or c['population']<MIN.get(cc,50000): continue
    n=c['name']
    if (cc,n) in DROP or (cc=='PK' and n in('Alipur','Kamra','Sahiwal','Bahawalnagar') and abs(c['latitude']-PICK[n][0])>.01): continue
    n=RENAME.get((cc,n),n)
    if cc not in KEEP_DIA: n=fold(n)
    label=n+(', '+c['admin1code'] if cc=='US' else '')
    a=[]
    f=fold(n)
    if f!=n: a.append(f)
    if (cc,n) in EXTRA: a.append(EXTRA[cc,n])
    if cc=='PK':
      seen=[]
      for x in c['alternatenames']:
        if re.fullmatch(r'[\u0600-\u06ff\u200c ]+',x):
          y=ar(x)
          if y not in seen: seen.append(y)
      a+=seen[:4]
    if any(ch in label+''.join(a) for ch in '|\n$'): sys.exit(label)
    p=c['population']
    if label in best and best[label][0]>=p: continue
    best[label]=(p,f"{label}|{c['latitude']:.3f}|{c['longitude']:.3f}|{off(c['timezone'])}|{' '.join(a)}")
  out[cc]=[v for _,v in sorted(best.values(),key=lambda t:-t[0])]
HEAD="""/// Cities offered for prayer times, largest first, one per line:
/// `name|latitude|longitude|UTC offset|other spellings`.
///
/// An empty offset means the city changes its clocks in the year, so the phone's
/// time zone is used. Data: GeoNames (geonames.org), CC BY 4.0.
/// Pakistan has every town GeoNames lists; other countries only the larger ones.
const cityData = <String, String>{
"""
s=HEAD+''.join(f"  '{cc}': '''\n"+'\n'.join(out[cc])+"\n''',\n" for cc in C)+"};\n"
open('lib/data/city_data.dart','w').write(s)
print(len(s.encode()),{k:len(v) for k,v in out.items()})
