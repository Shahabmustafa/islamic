/// Cities offered for prayer times, largest first, one per line:
/// `name|latitude|longitude|UTC offset|other spellings`.
///
/// An empty offset means the city changes its clocks in the year, so the phone's
/// time zone is used. Data: GeoNames (geonames.org), CC BY 4.0.
/// Pakistan has every town GeoNames lists; other countries only the larger ones.
const cityData = <String, String>{
  'PK': '''
Lahore|31.558|74.351|5|لاہور لاہۆر لوہور لہور
Karachi|24.861|67.010|5|کاراتشی کاراچی کراتشی کراچی
Peshawar|34.008|71.578|5|بیشاور پشاور پیشاور پېشاۋار
Faisalabad|31.416|73.090|5|فیصل آباد
Rawalpindi|33.597|73.048|5|راولبندی راولپندی راولپنڈی راولپنڈی شہر
Gujranwala|32.156|74.187|5|گوجرانوالہ
Multan|30.197|71.478|5|ملتان
Hyderabad|25.397|68.377|5|حیدر آباد حیدرآباد، سنڌ حیدرآباد حیدرآباد، سندہ
Quetta|30.184|67.001|5|کویتہ کوئٹہ کوټہ
Bannu|32.985|70.604|5|بنوں
Sargodha|32.086|72.674|5|سرگودہا
Sialkot|32.493|74.531|5|سیالکوټ سیالکوت، پاکستان سیالکوٹ
Bahawalpur|29.398|71.675|5|
Arifwala|30.291|73.066|5|
Dera Ismail Khan|31.831|70.902|5|
Muzaffarabad|34.370|73.471|5|مظفر آباد مظفرآباد
Battagram|34.677|73.023|5|
Chunian|30.966|73.979|5|تصیل چونیاں چنیان چونیان چونیاں
Jhang|31.270|72.317|5|جانغ صدر جہنگ صدر
Islamabad|33.721|73.043|5|اسلام آباد ئیسلامئاباد ئیسلاماباد اسلام اباد
Shekhupura|31.713|73.986|5|شیخوپورہ شیخوپورا شیخوپورہ، پاکستان
Gujrat|32.574|74.075|5|گجرات
Sukkur|27.703|68.859|5|سکر سکر، پاکستان سکہر
Sahiwal|30.666|73.102|5|ساہیوال ساہیوال، پاکستان
Okara|30.810|73.452|5|
Rahim Yar Khan|28.420|70.303|5|رحیم یار خان رحیمیارخان، پاکستان
Kasur|31.119|74.450|5|
Jalalpur Pirwala|29.505|71.222|5|جلالپور پیروالا
Dera Ghazi Khan|30.046|70.640|5|دیرہ غازیخان، پاکستان ڈیرہ غازی خان ډېرہ غازی خان
Pindi Bhattian|31.898|73.273|5|پندی بہتیان پنڈی بہٹیاں
Tando Bago|24.789|68.965|5|ٹنڈو باگو ٽنڊو باگو
Tando Allahyar|25.460|68.717|5|
Wah Cantt|33.771|72.751|5|
Chak Jhumra|31.568|73.183|5|
Bhawana|31.569|72.649|5|بہاونا بہوانہ ڀوانا
Larkana|27.559|68.212|5|
Nawabshah|26.239|68.404|5|
Burewala|30.167|72.650|5|
Mingora|34.779|72.363|5|Swat منگورا مینجورا مینگورہ مینګورہ
Sinjhoro|26.030|68.809|5|سنجہورو
Hafizabad|32.071|73.688|5|
Chiniot|31.721|72.978|5|چنیوټ چنیوت، پاکستان چنیوٹ
Mardan|34.198|72.050|5|مردان
Malir Cantonment|24.943|67.206|5|
Kamoke|31.975|74.223|5|
Abbottabad|34.146|73.212|5|
Saddiqabad|28.309|70.127|5|
Mirpur Khas|25.528|69.013|5|میرپور خاص میر پور خاص میرپور خاص، پاکستان
Skardu|35.298|75.634|5|سکردو
Muridke|31.803|74.258|5|مریدکی مریدڪی مریدکے موریدکی
Shahkot|31.571|73.485|5|
Bahawalnagar|29.998|73.253|5|بہاولپور
Kunri|25.179|69.566|5|
Muzaffargarh|30.073|71.194|5|مظفر گرہ، پاکستان مظفر گڑہ
Digri|25.157|69.111|5|
Jacobabad|28.282|68.438|5|جیکب اباد جیڪب آباد جیکب آباد جیکبآباد، پاکستان
Khuzdar|27.812|66.611|5|خضدار
Gilgit|35.919|74.312|5|کلکت گلگت گلیت
Gojra|31.149|72.683|5|جوجرا غوجرا گوجرا گوجرہ
Shikarpur|27.956|68.638|5|
Dadu|26.730|67.777|5|دادو
Talhar|24.885|68.814|5|
Qadirpur Ran|30.292|71.672|5|
Dajal|29.558|70.376|5|
Ahmadpur East|29.143|71.258|5|احمد پور احمد پور شرقیہ احمدپور احمدپور شرقی
Hub|25.026|66.885|5|
Dhirkot|34.039|73.577|5|
Garhi Khairo|28.057|67.979|5|
Khairpur|27.529|68.759|5|
Jhelum|32.934|73.731|5|جہلم جێہلۆم
Tando Adam|25.768|68.662|5|
Hasilpur|29.692|72.546|5|حاصل پور حاصلپور ہاسیلبور
Kamalia|30.727|72.646|5|کمالیا کمالیہ، پاکستان کمالیہ ڪمالیہ
Jampur|29.642|70.595|5|
Wazirabad|32.443|74.120|5|وزیر آباد وزیر اباد وزیراباد وزیرآباد
Kohat|33.582|71.449|5|
Layyah|30.961|70.939|5|
Shujaabad|29.881|71.293|5|
Eminabad|32.042|74.260|5|
Jaranwala|31.333|73.419|5|جرانوالا جرانوالہ، پاکستان جڑانوالا جڑانوالہ
Tordher|33.990|72.286|5|توردہر
Chishtian|29.797|72.858|5|ششتیان شریف چشتیا چشتیان چشتیان، پاکستان
Harunabad|29.612|73.138|5|
Jalalpur Jattan|32.641|74.206|5|
Umarkot|25.363|69.742|5|امرڪوٽ
Lodhran|29.534|71.632|5|
Moro|26.663|68.000|5|
Khanpur|28.647|70.657|5|
Attock|33.767|72.360|5|
Manjhand|25.908|68.237|5|
Mian Channun|30.441|72.357|5|
Bhakkar|31.627|71.065|5|
Narowal|32.102|74.873|5|
Chaman|30.918|66.453|5|چمن
Nankana Sahib|31.450|73.707|5|نانکانا صاحب نانڪانا صاحب ننکانہ صاحب
Mandi Bahauddin|32.587|73.491|5|
Mianwali|32.578|71.528|5|
Daur|26.455|68.318|5|
Daska|32.324|74.350|5|
Shakargarh|32.264|75.160|5|
Pakpattan|30.343|73.389|5|
Mailsi|29.801|72.174|5|تصیل میلسی میلسی
Dokri|27.374|68.097|5|دکری ڈوکری ڏوڪری
Mirpur|33.148|73.752|5|میرپور نیا میرپر شہر
Toba Tek Singh|30.971|72.483|5|
Haveli Lakha|30.451|73.694|5|
Shahdad Kot|27.847|67.907|5|
Charsadda|34.148|71.741|5|
Ghotki|28.004|69.316|5|
Sambrial|32.478|74.353|5|سمبریال سمبڑیال سمبڙیال
Badin|24.656|68.837|5|
Taunsa|30.704|70.651|5|
Phool Nagar|31.202|73.949|5|
Tando Muhammad Khan|25.124|68.537|5|
Pattoki|31.020|73.853|5|پتوکی پتوڪی
Shahdadpur|25.925|68.623|5|شہدادبور شہدادپور
Jauharabad|32.290|72.282|5|
Vihari|30.044|72.356|5|
Chichawatni|30.530|72.692|5|
Dera Murad Jamali|28.547|68.223|5|
Kotri|25.366|68.308|5|کوٹری
Kot Addu|30.469|70.967|5|
Sangla Hill|31.717|73.383|5|
Kharian|32.816|73.887|5|کہاریاں
Khushab|32.297|72.353|5|
Pasrur|32.263|74.663|5|پسرور
Pano Aqil|27.856|69.111|5|
Shabqadar|34.216|71.555|5|
Kot Radha Kishan|31.171|74.101|5|تصیل کوٹ رادہا کشن کوت رادہا کشن کوٹ رادہا کشن ڪوٽ راڌا ڪشن
Chakwal|32.933|72.854|5|
Renala Khurd|30.879|73.599|5|رینالا خورد رینالا خرد رینالہ خورد
Raja Jang|31.221|74.255|5|راجا جنگ راجہ جنگ
Model Town|31.481|74.326|5|
Dipalpur|30.670|73.653|5|دیپالپور دیپال پور
Qubo Saeed Khan|27.874|67.709|5|
Kandhkot|28.246|69.180|5|
Swabi|34.120|72.470|5|
Dijkot|31.217|72.996|5|دجکوت ڈجکوٹ
Khurarianwala|31.499|73.268|5|
Gambat|27.352|68.522|5|گمبت گمبٹ گمبٽ
Rohri|27.692|68.895|5|روہڙی روہڑی
Kabirwala|30.405|71.863|5|کبیر والا ڪبیر والا
Kunjah|32.530|73.975|5|کنجاہ
Daharki|28.054|69.702|5|
Dinga|32.641|73.720|5|دینگا ڈنگا ڈینگا
Thul|28.240|68.775|5|تہول ٺل
Nowshera|34.019|71.974|5|
Fort Abbas|29.193|72.855|5|
Ratodero|27.802|68.289|5|رتودیرو رتوڈیرو
Fatehjang|33.565|72.643|5|
Alahabad|30.877|74.055|5|
Khewra|32.649|73.011|5|
Talagang|32.928|72.416|5|
Kahna Nau|31.367|74.369|5|
Qambar|27.588|68.001|5|قمبر
Zahir Pir|28.813|70.523|5|
Hujra Shah Muqim|30.742|73.823|5|
Paharpur|32.105|70.971|5|
Turbat|26.001|63.048|5|تربت
Topi|34.070|72.621|5|
Bhalwal|32.266|72.898|5|بالوال بہلوال ڀلوال
Mirpur Mathelo|28.021|69.549|5|
Sarai Alamgir|32.905|73.755|5|سرائے عالمگیر
Batkhela|34.618|71.972|5|Malakand
Sakrand|26.138|68.274|5|
Tando Jam|25.428|68.529|5|تندو جام ٹنڈو جام ٽنڊو ڄام
Hala|25.815|68.422|5|ہالا ہالا، سند ہالا، سندہ ہالہ
Gwadar|25.122|62.325|5|جوادر گوادر
Rabwah|31.755|72.914|5|
Kahror Pakka|29.624|71.914|5|
Gujar Khan|33.254|73.304|5|گجر خاں گوجر خان گوجرخان
Kot Malik Barkhurdar|30.204|66.987|5|
Farooqabad|31.750|73.800|5|
Darya Khan|31.784|71.102|5|دریا خان دریاخان
Shorkot|31.910|70.878|5|
Minchinabad|30.164|73.569|5|
Mansehra|34.330|73.197|5|
Basirpur|30.578|73.839|5|
Lala Musa|32.701|73.957|5|لالہ موسی
Usta Muhammad|28.177|68.044|5|
Sibi|29.543|67.877|5|سبی
Pindi Gheb|33.241|72.265|5|
Phalia|32.431|73.579|5|
Sanghar|26.047|68.949|5|
Faqirwali|29.468|73.035|5|فقیروالی
Yazman|29.121|71.745|5|یزمان یزمان، پاکستان
Faruka|31.886|72.414|5|
Chitral|35.852|71.786|5|چترال چہترار چیترال
Jahangira|33.964|72.221|5|جہانگیرا
Haripur|33.998|72.935|5|
Jamrud|34.002|71.380|5|جمرود
Sharifabad|33.434|73.363|5|
Dullewala|31.834|71.436|5|دلیوالا دلےوالا
Pir Jo Goth|27.592|68.618|5|
Pabbi|34.010|71.794|5|
Lalian|31.825|72.801|5|لالیان لالیاں
Qabula|30.178|73.065|5|
Pir Mahal|30.767|72.435|5|
Mithi|24.737|69.797|5|
Kot Mumin|32.188|73.030|5|
Ubauro|28.164|69.731|5|اباؤرو اٻاوڙو یوباورو
Rajanpur|29.104|70.330|5|
Zhob|31.341|69.449|5|
Matli|25.043|68.656|5|ماتلی
Jahanian|30.039|71.817|5|
Rawalakot|33.858|73.760|5|راولا کوٹ راولاکوٹ
Buni|36.273|72.259|5|بنی
Hadali|32.640|74.569|5|
Sillanwali|31.825|72.541|5|سلانوالی سلاں والی
Nushki|29.552|66.023|5|
Jatoi Shimali|29.518|70.845|5|
Kotli|33.518|73.902|5|کوٹلی
Mustafabad|30.892|73.499|5|
Kamra|33.855|72.394|5|
Chak Thirty-one -Eleven Left|30.424|72.697|5|
Kanganpur|30.765|74.123|5|
Mach|29.864|67.330|5|
Kandiaro|27.059|68.210|5|
Thatta|24.747|67.924|5|ٹہٹہ ٺٽو
Fatehpur|31.178|71.205|5|
Pasni|25.263|63.469|5|پسنی
Kundian|32.458|71.479|5|کندیاں کوندیان کندیان، پاکستان
Sukheke Mandi|31.865|73.509|5|
Amangarh|34.006|71.930|5|
Dunyapur|29.803|71.743|5|
Sehwan|26.425|67.861|5|سیوستان سیوہڻ شریف سیہون شریف
Washuk|27.727|64.810|5|
Naushahra Virkan|31.963|73.971|5|
Choa Saidan Shah|32.720|72.986|5|چوآ سیدن شاہ چوآسیدن شاہ چوئا سعیدان
Chak|27.858|68.834|5|
Ladhewala Waraich|32.157|74.116|5|
Khalabat|34.060|72.890|5|
Kamar Mushani|32.843|71.362|5|کمر مشانی کمرمشانی
New Badah|27.342|68.032|5|
Tank|32.217|70.383|5|
Tandlianwala|31.034|73.133|5|تاندلیانوالا تاندلیانوالہ
Chak Azam Sahu|30.752|73.028|5|
Loralai|30.371|68.598|5|
Havelian|34.053|73.160|5|حویلیان حویلیاں
Lakki Marwat|32.607|70.912|5|
Hangu|33.532|71.059|5|
Risalpur Cantonment|34.060|71.993|5|
Tangi|34.301|71.652|5|
Mehrabpur|28.108|68.026|5|
Khangah Dogran|31.833|73.622|5|
Narang Mandi|31.904|74.516|5|نارنگ نارنگ منڈی نارنگ، پاکستان
Malakwal|32.554|73.213|5|ملکوال
Ranipur|27.287|68.506|5|رانی پور، سندہ رانیپور رانیپور، سند راڻیپور، سنڌ
Utmanzai|34.188|71.763|5|
Zaida|34.059|72.467|5|
Kashmor|28.433|69.584|5|
Alipur|29.382|70.911|5|
Bagh|33.981|73.776|5|
Naudero|27.667|68.361|5|
Setharja Old|27.213|68.469|5|
Mamu Kanjan|30.830|72.799|5|مامو کانجن ماموں کانجن
Sharqpur Sharif|31.461|74.101|5|
Bhera|32.482|72.909|5|بہیرہ تحصیل بہیرہ ڀیرا
Dursh Khela|35.000|72.452|5|
Raiwind|31.249|74.215|5|رائیوند رائے ونڈ
Khairpur Tamewah|29.581|72.238|5|
Kharan|28.585|65.415|5|
Chak Five Hundred Seventy-five|31.545|73.829|5|
Nok Kundi|28.827|62.750|5|
Nowshera Cantonment|33.998|71.998|5|
Mehar|27.180|67.821|5|
Khairpur Nathan Shah|27.091|67.735|5|
Pind Dadan Khan|32.587|73.045|5|
Upper Dir|35.207|71.877|5|
Ghauspur|28.139|69.082|5|
Akora Khattak|34.003|72.126|5|
Kalur Kot|32.155|71.266|5|
Bela|26.227|66.312|5|
Thal|35.478|72.244|5|
Garh Maharaja|30.834|71.905|5|
Jahanian Shah|31.805|72.277|5|
Mastung|29.800|66.846|5|
Manhala|31.533|74.550|5|
Hajira|33.774|73.894|5|ہجیرہ
Mananwala|31.588|73.689|5|
Fazilpur|32.176|75.066|5|
Talamba|30.527|72.241|5|
Jhawarian|32.362|72.623|5|
Nasirabad|27.381|67.916|5|
Bhimber|32.975|74.078|5|
Sita Road|27.033|67.850|5|
Jaglot|35.688|74.624|5|
Chawinda|32.344|74.705|5|
Kalat|29.027|66.594|5|
Daud Khel|32.875|71.571|5|
Mitha Tiwana|32.245|72.106|5|
Hazro|33.910|72.492|5|حضرو حضرو، پنجاب
Dunga Bunga|29.750|73.243|5|دونگہ بونگہ ڈونگا بونگا ڈونگہ بونگہ
Karor|31.225|70.952|5|
Kot Diji|27.342|68.708|5|
Jiwani|25.049|61.746|5|
Murree|33.908|73.390|5|مری
Mian Sahib|28.153|68.642|5|
Ahmadpur Sial|30.678|71.743|5|
Kulachi|31.931|70.460|5|
Pishin|30.582|66.994|5|پشی
Chak One Hundred Twenty Nine Left|30.429|73.045|5|
Harappa|30.633|72.870|5|ہارابا ہاراپا ہړپہ ہڑپہ
Pallandri|33.715|73.684|5|
Zafarwal|32.345|74.900|5|ظفروال
Kot Samaba|28.552|70.468|5|
Kahuta|33.592|73.387|5|کاہوتا کہوتہ کہوٹا کہوٹہ
Khanpur Mahar|27.841|69.413|5|
Hingorja|27.211|68.416|5|
Naukot|24.858|69.402|5|
Kuri Dulal|33.384|73.264|5|
Bhaun|32.860|72.757|5|
Chaksawari|33.264|73.785|5|
Kotli Loharan|32.589|74.495|5|
Shahpur Chakar|26.154|68.650|5|شاہپورچاڪر شاہپور چکر
Chhor|25.513|69.784|5|
Oghi|34.498|73.014|5|
Pad Idan|26.775|68.301|5|
Kot Ghulam Muhammad|32.333|74.547|5|
Lawa|32.697|71.933|5|
Surkhpur|32.718|74.448|5|
Sook Kalan|32.597|74.147|5|
Dhoro Naro|25.505|69.571|5|
Dhaunkal|32.406|74.137|5|دہونکل
Khangarh|29.914|71.161|5|
Sarai Naurang|32.826|70.781|5|
Gharo|24.742|67.585|5|
Jhol|25.955|68.889|5|
Baddomalhi|31.990|74.664|5|بادومالہی بدو ملہی بدوملہی
Bhit Shah|25.806|68.491|5|
Dayal|33.312|73.703|5|
Khai Gala|33.846|73.827|5|کائی غلا کہائیگلا
Matiari|25.597|68.447|5|
Warah|27.448|67.797|5|
Chuhar Jamali|24.394|67.993|5|
Lachi|33.383|71.337|5|
Taftan|28.947|61.587|5|
Jand|33.433|72.019|5|
Dera Bugti|29.036|69.158|5|
Musa Banda/Musa khan kallay|34.034|72.482|5|
Tharu Shah|26.942|68.118|5|
Naushahro Firoz|26.840|68.123|5|
Baffa|34.438|73.224|5|
Gadani|25.119|66.732|5|
Bhopalwala|32.430|74.364|5|
Dadhar|29.475|67.652|5|
Bhan|26.558|67.721|5|
Goth Radhan|27.198|67.953|5|
Islamgarh|33.190|73.838|5|
Uthal|25.807|66.622|5|
Kaleke Mandi|31.976|73.600|5|
Johi|26.692|67.614|5|جوہی
Mangla|31.893|72.382|5|
Shahr Sultan|29.575|71.022|5|
Karimabad|36.327|74.661|5|Hunza کریم آباد
Sodhri|32.462|74.182|5|سودہرا سوہدرہ
Kalabagh|32.962|71.546|5|کالا باغ
Kallar Kahar|32.780|72.698|5|
Dhanot|29.580|71.752|5|
Harnoli|32.279|71.554|5|
Sarai Sidhu|30.595|71.970|5|
Saidpur|33.742|73.070|5|
Daira Din Panah|30.571|70.937|5|
Garhiyasin|27.906|68.512|5|
Madeji|27.753|68.452|5|
Sobhodero|27.305|68.397|5|
Dalbandin|28.888|64.406|5|
Daulatpur|26.502|67.971|5|
Bhag|29.042|67.824|5|
Rojhan|28.687|69.954|5|
Rasulnagar|32.328|73.780|5|
Bhiria|26.910|68.195|5|
Harnai|30.101|67.938|5|
Mankera|31.388|71.440|5|
Shahpur|32.268|72.469|5|
Muhammad Pur|30.710|73.018|5|
Karak|33.116|71.094|5|
Lakhi|27.849|68.700|5|
Surab|28.493|66.260|5|
Chak One Hundred Thirty-eight Nine Left|30.560|72.967|5|
Ormara|25.210|64.636|5|اورمارا اورمارہ اورماڑا اورماڑہ
Chamber|25.294|68.812|5|
Kalaswala|32.201|74.649|5|
Islamkot|24.699|70.180|5|
Liliani|32.204|72.951|5|
Mirwah Gorchani|25.310|69.050|5|
Bhagowal|32.438|74.669|5|بہاگووال
Abdul Khel|32.400|70.913|5|
Hattian Bala|34.170|73.734|5|
Daultala|33.193|73.141|5|
Diplo|24.467|69.581|5|
Kohlu|29.903|69.231|5|
Jandiala Sher Khan|31.821|73.918|5|
Daromehar|24.794|68.180|5|
Bhagwal|32.821|73.955|5|بہگوال  گجرات
Sanjwal|33.761|72.433|5|
Miro Khan|27.760|68.092|5|
Sehnsa|33.514|73.755|5|
Inzari|34.669|71.389|5|
Kot Sultan|30.774|70.931|5|
Khar|34.736|71.527|5|Bajaur
Gahkuch|36.177|73.764|5|
Khadro|26.147|68.718|5|کڏڙو کہڈرو
Berani|25.785|68.808|5|
Mirdad Muafi|30.677|72.929|5|
Tibbi Jay Singh|30.877|73.216|5|
Chak Ninety-eight -Nine Left|30.595|73.113|5|
Chak One Hundred Twelve -Nine Left|30.536|73.139|5|
Chak Sixty-five A Gugera Distributary|30.819|73.227|5|
Begowala|32.438|74.268|5|
Tangwani|28.279|68.998|5|
Bozdar Wada|27.183|68.636|5|
Jati|24.355|68.267|5|
Rustam|27.967|68.804|5|
Darya Khan Marri|26.678|68.287|5|
Sohbatpur|28.520|68.543|5|صحبت پور صحبتپور
Doaba|33.425|70.737|5|
Mirpur Bhtoro|24.729|68.260|5|
Sann|26.040|68.138|5|
Samaro|25.281|69.396|5|
Barkhan|29.898|69.526|5|بارکہان
Arbora|34.462|73.057|5|
Bandhi|26.588|68.302|5|
Karaundi|26.897|68.406|5|
Kaure Shah Zerin|30.842|73.108|5|
Mirpur Sakro|24.547|67.628|5|
Chak One Hundred Ninety Nine A Left|30.626|72.925|5|
Adilpur|27.937|69.319|5|
Khuiratta|33.357|74.028|5|کہوئیراتا کہوئی رٹہ
Chak Ninety-nine -Nine Left|30.617|73.122|5|
Bagarji|27.754|68.759|5|
Athhmuqam|34.589|73.913|5|
Chak One Hundred Eighty-six Nine Left|30.587|72.953|5|
Garhi Dupatta|34.226|73.615|5|
Goth Phulji|26.881|67.682|5|
Chak One Hundred Eighty-five A Nine Left|30.564|72.929|5|
Rajo Khanani|24.984|68.854|5|
Alik Ghund|30.490|67.522|5|
Charhoi|33.302|73.955|5|
Dinan Bashnoian Wala|29.766|73.266|5|دینن بشنوئیاں والہ
Thamewali|32.784|71.781|5|
Chak One Hundred Eighty-seven Nine Left|30.606|72.957|5|
Chak One Hundred Twenty-nine -Nine Left|30.568|73.013|5|
Jam Sahib|26.296|68.629|5|
Kandiari|26.916|68.522|5|
Kadhan|24.480|68.986|5|
Goth Garelo|27.435|68.076|5|
Nazir Town|33.306|73.483|5|
Chak One Hundred Eight -Nine Left|30.560|73.093|5|
Khadan Khak|30.752|67.711|5|
Chak One Hundred Three Seven Right|30.617|72.845|5|
Chak One Hundred Forty-two Nine Left|30.552|72.948|5|
Pithoro|25.511|69.378|5|
Duki|30.153|68.573|5|
Chak One Hundred Thirty-nine Nine Left|30.530|72.989|5|
Chak One Hundred Eighteen Nine Left|30.478|73.056|5|
Nabisar|25.067|69.643|5|
Chak One Hundred -Nine Left|30.594|73.090|5|
Yougu|35.184|76.159|5|
Narwanwala|31.392|73.579|5|
Chak One Hundred Ten -Nine Left|30.564|73.139|5|
Kario Ghanwar|24.808|68.605|5|
Chak One Hundred Forty Nine Left|30.498|72.985|5|
Chak Three Ten Left|30.582|72.881|5|
Chak Sixty-eight-Four Right|30.752|73.203|5|
Chak Fifty-six -Four Right|30.740|73.093|5|
Chak Hundred One|30.644|72.926|5|
Chak One Hundred Four -Nine Left|30.595|73.030|5|
Chak One Hundred Twenty-one Nine Left|30.429|73.008|5|
Chak One Hundred Fifty-three -Nine Left|30.445|72.992|5|
Chak Eighty-eight -Six Right|30.717|73.082|5|
Batwar Salarzai|34.926|71.514|5|
Chak One Hundred Seventeen Nine Left|30.498|73.080|5|
Chak One Hundred Forty-three Nine Left|30.530|72.940|5|
Chak One Hundred Thirty-two -Nine Left|30.623|73.013|5|
Chak One Hundred Eighty-eight Nine A Left|30.622|72.960|5|
Chak One Hundred Forty-one Nine Left|30.516|72.964|5|
Chak Ninety-nine -Six Right|30.636|73.002|5|
Chak One Hundred Six -Nine Left|30.569|73.051|5|
Goth Shams Pir|24.844|66.922|5|
Goth Faridabad|27.458|68.230|5|
Chak Pindi|32.597|73.973|5|
Nao Mian Sahib|28.154|68.637|5|
Mehmand Chak|32.785|73.823|5|
Mughalabad|33.897|73.425|5|
Bulri|24.867|68.333|5|
Chak One Hundred Four Seven Right|30.619|72.824|5|
Bhata|33.420|73.301|5|
Miran Shah|33.001|70.071|5|North Waziristan میران شاہ میرانشا میرانشاہ
Shingli Bala|34.679|72.985|5|شنگلی بالا
Phulra|34.335|73.056|5|
Alizai|33.536|70.346|5|الیزای، کورام
Lollianwala|32.665|73.558|5|
Amirabad|34.187|73.091|5|
Kakad Wari Dir Upper|34.998|72.073|5|
Cherat Cantonement|33.823|71.893|5|
Keti Bandar|24.144|67.451|5|کیٹی بندر ڪیٽی بندر
Tando Mitha Khan|25.996|69.203|5|
Dittewal|32.597|73.990|5|
Wana|32.299|69.573|5|South Waziristan
Landi Kotal|34.099|71.141|5|
Shooli Bazar|25.568|62.144|5|شولیگ
Chak Eighty Three Twelve L|30.281|72.502|5|
Chak Seventy-five - Five Right|30.726|73.250|5|
Barishal|36.322|74.695|5|
Banian|32.618|73.992|5|
Bakhri Ahmad Khan|30.736|70.838|5|
Dandot RS|32.642|72.975|5|
Chowki Jamali|28.019|67.921|5|
Basti Dosa|30.788|70.869|5|
Kot Rajkour|32.412|74.629|5|
Keshupur|32.260|72.500|5|
Muhammad Moryal Sahito Jo Goth|27.168|68.403|5|
Mehar Ali Brohi|28.056|67.970|5|
Sarni|34.317|73.049|5|
Dil Sher Brohi|28.046|68.072|5|دل شیر بروہی
Ashanagro Koto|34.108|72.245|5|
Gulishah Kach|32.671|70.339|5|
Khandowa|32.743|72.735|5|
Moza Shahwala|30.806|70.849|5|
Shinpokh|34.330|71.179|5|
Noorabad|34.252|71.967|5|
Dregun|34.598|73.587|5|
Datta Khel|32.908|69.745|5|دتہ خېل ہذا یکفی
Basra|32.366|72.698|5|
Basti Aukharvand|30.773|70.858|5|
Abdullah Khaskheli|25.281|69.325|5|
Nooriabad|25.175|67.800|5|
Dajjal wala|30.779|70.885|5|
Ziarat|30.382|67.726|5|
Dhok Awan|32.845|72.524|5|
Maimola|34.635|71.611|5|
Timargara|34.827|71.844|5|Timergara Lower Dir
Tolti|35.028|76.092|5|
Shigar|35.424|75.739|5|
Saidu Sharif|34.747|72.356|5|
Qila Saifullah|30.701|68.360|5|
Qila Abdullah|30.728|66.661|5|
Patan|35.110|73.008|5|
Parachinar|33.900|70.100|5|Kurram باراتشینار پاراچنار پاڑاچنار پاړہ چنار
Panjgur|26.972|64.095|5|
Nagir|36.275|74.720|5|
Musa Khel Bazar|30.859|69.822|5|
Malakand|34.566|71.930|5|
Khaplu|35.162|76.334|5|
Khanewal|30.302|71.932|5|
Dera Allahyar|28.374|68.351|5|
Jamshoro|25.436|68.280|5|
Gandava|28.613|67.486|5|
Daggar|34.511|72.484|5|
Chilas|35.413|74.104|5|چلاس
Awaran|26.457|65.231|5|
Aliabad|36.307|74.615|5|
Jhang City|31.306|72.326|5|
Alpurai|34.920|72.633|5|
Dambudas|35.598|75.225|5|
Eidghah|35.347|74.856|5|
Dasu|35.292|73.291|5|
Athmuqam|34.572|73.897|5|
''',
  'IN': '''
Mumbai|19.073|72.883|5.5|
Delhi|28.652|77.231|5.5|
Bengaluru|12.972|77.594|5.5|
Hyderabad|17.384|78.456|5.5|
Ahmedabad|23.026|72.587|5.5|
Chennai|13.088|80.278|5.5|
Kolkata|22.563|88.363|5.5|
Surat|21.196|72.830|5.5|
Pune|18.520|73.855|5.5|
Jaipur|26.920|75.788|5.5|
Kanpur|26.465|80.350|5.5|
Navi Mumbai|19.037|73.016|5.5|
Lucknow|26.839|80.923|5.5|
Nagpur|21.146|79.085|5.5|
Coimbatore|11.006|76.966|5.5|
Indore|22.718|75.833|5.5|
Thane|19.197|72.964|5.5|
Vadodara|22.299|73.208|5.5|
Bhopal|23.255|77.403|5.5|
Rasapudipalem|17.733|83.316|5.5|
Pimpri-Chinchwad|18.619|73.804|5.5|
Patna|25.594|85.136|5.5|
Kallakurichi|11.734|78.959|5.5|
Ludhiana|30.912|75.854|5.5|
Nashik|19.997|73.791|5.5|
Madurai|9.919|78.120|5.5|
Tirunelveli|8.727|77.684|5.5|
Agra|27.183|78.017|5.5|
Faridabad|28.411|77.313|5.5|
Rajkot|22.292|70.793|5.5|
Najafgarh|28.609|76.980|5.5|
Jamshedpur|22.803|86.185|5.5|
Gorakhpur|29.448|75.672|5.5|
Pimpri|18.623|73.807|5.5|
Kalyan|19.244|73.136|5.5|
Dombivali|19.217|73.083|5.5|
Meerut|28.980|77.706|5.5|
Virar|19.456|72.811|5.5|
Nowrangapur|19.231|82.548|5.5|
Srinagar|34.086|74.806|5.5|
Ghaziabad|28.665|77.439|5.5|
Dhanbad|23.798|86.430|5.5|
Aurangabad|19.878|75.342|5.5|
Varanasi|25.317|83.010|5.5|
Amritsar|31.622|74.875|5.5|
Vijayawada|16.507|80.647|5.5|
Ranchi|23.343|85.309|5.5|
Jabalpur|23.167|79.950|5.5|
Prayagraj|25.445|81.843|5.5|
Visakhapatnam|17.680|83.202|5.5|
Jodhpur|26.268|73.006|5.5|
Gwalior|26.230|78.173|5.5|
Teni|10.011|77.478|5.5|
Howrah|22.577|88.319|5.5|
Raipur|21.233|81.633|5.5|
Tiruchirappalli|10.816|78.697|5.5|
Kota|25.183|75.839|5.5|
Shivaji Nagar|18.530|73.853|5.5|
Sholapur|17.672|75.910|5.5|
Chandigarh|30.736|76.788|5.5|
Tiruppur|11.115|77.355|5.5|
Guwahati|26.184|91.746|5.5|
Hubballi|15.348|75.134|5.5|
Mysuru|12.298|76.639|5.5|
Salem|11.654|78.155|5.5|
Gurugram|28.460|77.026|5.5|
Bhubaneswar|20.272|85.834|5.5|
Bhiwandi|19.300|73.059|5.5|
Jalandhar|31.326|75.579|5.5|
Rohini|28.743|77.068|5.5|
Kanayannur|9.967|76.267|5.5|
Bhayandar|19.302|72.851|5.5|
Narela|28.853|77.093|5.5|
Thiruvananthapuram|8.486|76.949|5.5|
Aligarh|27.881|78.075|5.5|
Bareilly|28.367|79.432|5.5|
Moradabad|28.839|78.777|5.5|
Warangal|18.000|79.583|5.5|
Dharavi|19.050|72.867|5.5|
Guntur|16.300|80.457|5.5|
Puducherry|11.934|79.830|5.5|
Jajmau|26.430|80.409|5.5|
Amravati|20.933|77.750|5.5|
Bikaner|28.018|73.315|5.5|
Kochi|9.940|76.260|5.5|
Bhilai|21.209|81.428|5.5|
Cuttack|20.465|85.879|5.5|
Borivli|19.235|72.860|5.5|
Bhavnagar|21.763|72.153|5.5|
Sangli|16.854|74.564|5.5|
Jamnagar|22.473|70.067|5.5|
Jammu|32.735|74.862|5.5|
Bokaro|23.669|86.152|5.5|
Nanded|19.160|77.315|5.5|
Kozhikode|11.248|75.780|5.5|
Kolhapur|16.696|74.232|5.5|
Nellore|14.450|79.987|5.5|
Kalaburagi|17.336|76.838|5.5|
Ajmer|26.452|74.639|5.5|
Dehradun|30.324|78.034|5.5|
Erode|11.343|77.727|5.5|
Durgapur|23.516|87.308|5.5|
Ulhasnagar|19.217|73.150|5.5|
Loni|28.751|77.290|5.5|
Siliguri|26.710|88.429|5.5|
Ujjain|23.182|75.776|5.5|
Bilimora|20.770|72.961|5.5|
Karol Bagh|28.651|77.191|5.5|
Asansol|23.683|86.983|5.5|
Mangaluru|12.917|74.856|5.5|
Belagavi|15.852|74.504|5.5|
Saharanpur|29.968|77.545|5.5|
Vellore|12.918|79.133|5.5|
Bhatpara|22.866|88.401|5.5|
Malegaon|20.550|74.535|5.5|
Gaya|24.797|85.004|5.5|
Ambattur|13.098|80.162|5.5|
Jalgaon|21.003|75.566|5.5|
Kurnool|15.829|78.036|5.5|
Ramgundam|18.801|79.452|5.5|
Udaipur|24.586|73.713|5.5|
Maheshtala|22.509|88.253|5.5|
Patiala|30.336|76.392|5.5|
Shyamnagar|22.833|88.367|5.5|
Davangere|14.467|75.927|5.5|
Akola|20.710|76.998|5.5|
Rajpur Sonarpur|22.438|88.432|5.5|
Korba|22.346|82.696|5.5|
Jhansi|25.459|78.580|5.5|
Thoothukudi|8.767|78.134|5.5|
Ballari|15.142|76.924|5.5|
Bhagalpur|25.244|86.972|5.5|
Agartala|23.836|91.279|5.5|
Kakinada|16.960|82.238|5.5|
Latur|18.397|76.568|5.5|
Panihati|22.691|88.374|5.5|
Rajamahendravaram|17.005|81.778|5.5|
Dhule|20.901|74.777|5.5|
Rohtak|28.894|76.589|5.5|
Ahilyanagar|19.095|74.738|5.5|
Kollam|8.881|76.585|5.5|
Bilaspur|22.080|82.155|5.5|
Bhilwara|25.347|74.641|5.5|
Brahmapur|19.312|84.793|5.5|
Muzaffarpur|26.123|85.391|5.5|
Punasa|22.235|76.393|5.5|
Muzaffarnagar|29.471|77.703|5.5|
Avadi|13.115|80.110|5.5|
Kadapa|14.480|78.823|5.5|
Kukatpally|17.485|78.414|5.5|
Kamarhati|22.671|88.375|5.5|
Mathura|27.503|77.672|5.5|
Chanda|19.951|79.295|5.5|
Vijayapura|16.824|75.715|5.5|
Shivamogga|13.932|75.568|5.5|
Alwar|27.562|76.625|5.5|
Shahjanpur|27.882|79.909|5.5|
Junagadh|21.520|70.460|5.5|
New Delhi|28.621|77.215|5.5|
Thrissur|10.517|76.217|5.5|
Nizamabad|18.672|78.099|5.5|
Tumkur|13.341|77.102|5.5|
Parbhani|19.269|76.771|5.5|
Hisar|29.154|75.723|5.5|
Firozabad|27.151|78.398|5.5|
Kulti|23.732|86.844|5.5|
Karnal|29.692|76.984|5.5|
Barddhaman|23.256|87.857|5.5|
Gundupalaiyam|11.941|79.803|5.5|
Barasat|22.722|88.482|5.5|
Mulugu|18.191|79.943|5.5|
Bihar Sharif|25.201|85.524|5.5|
Bali|22.649|88.341|5.5|
Rampur|28.810|79.027|5.5|
Darbhanga|26.152|85.897|5.5|
Panipat|29.387|76.968|5.5|
Tirupati|13.636|79.420|5.5|
Greater Noida|28.496|77.536|5.5|
Noida|28.580|77.330|5.5|
Aizawl|23.729|92.718|5.5|
Gandhinagar|23.217|72.683|5.5|
Dindigul|10.369|77.980|5.5|
Thanjavur|10.785|79.139|5.5|
Karimnagar|18.439|79.129|5.5|
Dewas|22.966|76.055|5.5|
Sonipat|28.995|77.019|5.5|
Ichalkaranji|16.691|74.461|5.5|
Bathinda|30.207|74.939|5.5|
Jalna|19.841|75.886|5.5|
Kirari Sulemannagar|28.697|77.065|5.5|
Satna|24.577|80.827|5.5|
Purnia|25.779|87.474|5.5|
Imphal|24.808|93.944|5.5|
Saugor|23.839|78.739|5.5|
Kushinagar|26.741|83.887|5.5|
Rourkela|22.225|84.864|5.5|
Durg|21.191|81.276|5.5|
Anantapur|14.678|77.608|5.5|
Ratlam|23.330|75.040|5.5|
Ranipet|12.925|79.333|5.5|
Lal Bahadur Nagar|17.348|78.558|5.5|
Arrah|25.556|84.663|5.5|
Baranagar|22.641|88.377|5.5|
Gajuwaka|17.700|83.217|5.5|
Etawah|26.776|79.021|5.5|
Ambarnath|19.200|73.167|5.5|
Naihati|22.894|88.415|5.5|
Bharatpur|27.217|77.490|5.5|
Begusarai|25.419|86.134|5.5|
Tiruvottiyur|13.158|80.302|5.5|
Gandhidham|23.083|70.133|5.5|
Mau|25.942|83.561|5.5|
Sikar|27.612|75.140|5.5|
Ramagundam|18.755|79.474|5.5|
Hapur|28.730|77.781|5.5|
Farrukhabad|27.391|79.579|5.5|
Alappuzha|9.490|76.326|5.5|
Katihar|25.539|87.570|5.5|
Sri Ganganagar|29.920|73.875|5.5|
Rewa|24.533|81.292|5.5|
Uluberiya|22.476|88.099|5.5|
Sivakasi|9.450|77.798|5.5|
Karur|10.958|78.081|5.5|
Raichur|16.205|77.356|5.5|
Pallavaram|12.968|80.150|5.5|
Ooty|11.413|76.695|5.5|
Pali|25.773|73.323|5.5|
Hosur|12.736|77.833|5.5|
Vizianagaram|18.117|83.411|5.5|
Shrirampur|22.753|88.342|5.5|
Quthbullapur|17.501|78.458|5.5|
Nadiad|22.694|72.862|5.5|
Nagercoil|8.179|77.432|5.5|
Karawalnagar|28.727|77.270|5.5|
Mango|22.828|86.216|5.5|
Murwara|23.838|80.394|5.5|
Kanchipuram|12.835|79.700|5.5|
Singrauli|24.200|82.675|5.5|
Mirzapur|25.145|82.565|5.5|
Kharagpur|22.340|87.325|5.5|
Eluru|16.713|81.104|5.5|
Raniganj|17.428|78.494|5.5|
Yamuna Nagar|30.128|77.284|5.5|
Raurkela Industrial Township|22.200|84.862|5.5|
Bidar|17.908|77.515|5.5|
Munger|25.375|86.475|5.5|
Nandyal|15.478|78.484|5.5|
Panchkula|30.695|76.850|5.5|
Burhanpur|21.309|76.230|5.5|
Morvi|22.817|70.838|5.5|
Anand|22.553|72.955|5.5|
Ongole|15.504|80.045|5.5|
Hosapete|15.270|76.387|5.5|
Nangloi Jat|28.680|77.068|5.5|
Secunderabad|17.504|78.543|5.5|
Deoghar|24.490|86.699|5.5|
Chapra|25.780|84.747|5.5|
Khandwa|21.824|76.351|5.5|
Puri|19.798|85.825|5.5|
Morena|26.499|77.995|5.5|
Gyanpur|25.333|82.466|5.5|
Bulandshahr|28.404|77.858|5.5|
Bhind|26.567|78.787|5.5|
Bhalswa Jahangirpur|28.736|77.167|5.5|
Khammam|17.248|80.144|5.5|
Sambhal|28.585|78.570|5.5|
Bhiwani|28.793|76.140|5.5|
Panvel|18.989|73.110|5.5|
Ambala|30.361|76.798|5.5|
Kumarapalayam|11.445|77.711|5.5|
Machilipatnam|16.187|81.139|5.5|
Mahesana|23.599|72.385|5.5|
Mahbubnagar|16.744|77.986|5.5|
Sambalpur|21.465|83.976|5.5|
Bhusawal|21.044|75.785|5.5|
Raebareli|26.231|81.233|5.5|
Haridwar|29.948|78.160|5.5|
Phusro|23.756|86.005|5.5|
Adoni|15.628|77.275|5.5|
Sujangarh|27.700|74.467|5.5|
Sirsa|29.535|75.029|5.5|
Dinapur Nizamat|25.638|85.051|5.5|
Bahraigh|27.574|81.595|5.5|
Karaikkudi|10.066|78.768|5.5|
Sultan Pur Majra|28.690|77.076|5.5|
Guna|24.647|77.311|5.5|
Chandannagar|22.862|88.368|5.5|
Baharampur|24.105|88.252|5.5|
Shahuwadi|16.910|73.947|5.5|
Madanapalle|13.550|78.503|5.5|
Shivpuri|25.424|77.662|5.5|
Surendranagar|22.727|71.649|5.5|
Neyveli|11.609|79.499|5.5|
Silchar|24.827|92.798|5.5|
Proddatur|14.750|78.548|5.5|
Hugli|22.909|88.397|5.5|
Hashtsal|28.634|77.058|5.5|
Amroha|28.903|78.470|5.5|
Chhindwara|22.057|78.940|5.5|
Tambaram|12.925|80.127|5.5|
Bhetia|22.793|86.141|5.5|
Pathankot|32.275|75.653|5.5|
Badlapur|19.155|73.266|5.5|
Cuddalore|11.756|79.767|5.5|
Shimla|31.104|77.167|5.5|
Gadag-Betageri|15.417|75.617|5.5|
Gadag|15.430|75.630|5.5|
Veraval|20.908|70.368|5.5|
Navsari|20.942|72.925|5.5|
Bahadurgarh|28.693|76.936|5.5|
Haldia|22.060|88.110|5.5|
Raiganj|25.613|88.124|5.5|
Malda|25.004|88.146|5.5|
Jaunpur|25.754|82.687|5.5|
Deoli|28.503|77.231|5.5|
Bharuch|21.695|72.981|5.5|
Hoshiarpur|31.537|75.913|5.5|
Jind|29.316|76.315|5.5|
Kumbakonam|10.962|79.391|5.5|
Mohali|30.680|76.722|5.5|
Fatehpur|25.928|80.813|5.5|
Tonk|26.166|75.788|5.5|
Udupi|13.335|74.746|5.5|
Thenali|16.243|80.640|5.5|
Sitapur|27.562|80.683|5.5|
Alandur|13.002|80.206|5.5|
Bhadravati|13.848|75.705|5.5|
Vapi|20.372|72.905|5.5|
Moga|30.814|75.169|5.5|
Raj-Nandgaon|21.097|81.029|5.5|
Robertsonpet|12.956|78.275|5.5|
Unnao|26.547|80.488|5.5|
Budaun|28.038|79.127|5.5|
Madhyamgram|22.689|88.446|5.5|
Chittoor|13.211|79.096|5.5|
Jamuria|23.705|87.079|5.5|
Jaigaon|26.848|89.376|5.5|
Batala|31.809|75.203|5.5|
Orai|25.990|79.453|5.5|
Saharsa|25.875|86.596|5.5|
Vidisha|23.526|77.811|5.5|
Hanumangarh|29.582|74.329|5.5|
Thanesar|29.973|76.832|5.5|
Hassan|13.007|76.096|5.5|
Kishangarh|26.590|74.854|5.5|
Dalupura|28.606|77.319|5.5|
Rudrapur|28.980|79.400|5.5|
Nalgonda|17.054|79.267|5.5|
Hazaribagh|23.992|85.362|5.5|
Medinipur|22.421|87.323|5.5|
Balurghat|25.221|88.777|5.5|
Fyzabad|26.775|82.150|5.5|
Dinapore|25.637|85.048|5.5|
Porbandar|21.642|69.609|5.5|
Banda|25.478|80.335|5.5|
Hindupur|13.828|77.491|5.5|
Beawar|26.101|74.320|5.5|
Anantnag|33.731|75.154|5.5|
Serilingampalle|17.493|78.302|5.5|
Raigarh|21.898|83.397|5.5|
Malkajgiri|17.448|78.526|5.5|
Shantipur|23.247|88.433|5.5|
Bhuj|23.254|69.669|5.5|
Barakpur|22.766|88.363|5.5|
Hajipur|25.685|85.210|5.5|
Sasaram|24.949|84.016|5.5|
Bhimavaram|16.541|81.523|5.5|
Beed|18.989|75.756|5.5|
Burari|28.756|77.199|5.5|
Krishnanagar|23.406|88.491|5.5|
Chitradurga|14.223|76.400|5.5|
Dibrugarh|27.480|94.908|5.5|
Abohar|30.145|74.196|5.5|
Tiruvannamalai|12.227|79.075|5.5|
Kaithal|29.802|76.400|5.5|
Balasore|21.493|86.933|5.5|
Godhra|22.775|73.615|5.5|
Shillong|25.569|91.883|5.5|
Rewari|28.199|76.618|5.5|
Basirhat City|22.661|88.855|5.5|
Chhatarpur|24.918|79.589|5.5|
Mandsaur|24.072|75.070|5.5|
Chas|23.636|86.167|5.5|
Palanpur|24.171|72.438|5.5|
Lakhimpur|27.948|80.779|5.5|
Valsad|20.610|72.934|5.5|
Damoh|23.833|79.442|5.5|
Haldwani|29.223|79.529|5.5|
Habra|22.842|88.656|5.5|
Kolar|13.138|78.130|5.5|
Srikakulam|18.299|83.898|5.5|
Mandya|12.522|76.897|5.5|
Madhurampur Dehri|24.969|84.196|5.5|
Kanchrapara|22.960|88.428|5.5|
Dimapur|25.912|93.722|5.5|
Maler Kotla|30.531|75.879|5.5|
Siwan|26.221|84.356|5.5|
Kalol|23.247|72.495|5.5|
Bankura|23.232|87.072|5.5|
Patan|23.851|72.130|5.5|
Gonda City|27.132|81.953|5.5|
Dhaulpur|26.693|77.880|5.5|
Gondia|21.460|80.192|5.5|
Palakkad|10.773|76.654|5.5|
Bettiah|26.802|84.503|5.5|
Palwal|28.145|77.325|5.5|
Etah|27.559|78.657|5.5|
Pilibhit|28.631|79.804|5.5|
Rajapalayam|9.453|77.553|5.5|
Botad|22.169|71.667|5.5|
Deoria|26.502|83.779|5.5|
Nimach|24.459|74.866|5.5|
Khardah|22.719|88.378|5.5|
Yavatmal|20.393|78.132|5.5|
Halisahar|22.932|88.419|5.5|
Khanna|30.705|76.222|5.5|
Titagarh|22.743|88.373|5.5|
Mustafabad|28.720|77.268|5.5|
Hathras|27.596|78.052|5.5|
Jorhat|26.758|94.203|5.5|
Lalitpur|24.690|78.419|5.5|
Guntakal|15.171|77.362|5.5|
Pithampur|22.602|75.696|5.5|
Mothihari|26.649|84.917|5.5|
Kanhangad|12.308|75.106|5.5|
Jagdalpur|19.081|82.021|5.5|
Jagadhri|30.167|77.304|5.5|
Darjiling|27.033|88.267|5.5|
Kurichchi|10.961|76.974|5.5|
Dam Dam|22.633|88.423|5.5|
Hardoi|27.395|80.132|5.5|
Puruliya|23.331|86.363|5.5|
Dharmavaram|14.414|77.720|5.5|
Gokalpur|28.703|77.290|5.5|
Bhadreswar|22.824|88.338|5.5|
Nagaon|26.350|92.667|5.5|
Vejalpur|22.690|73.563|5.5|
Chikmagalur|13.322|75.774|5.5|
Bhadrak|21.054|86.516|5.5|
Sawai Madhopur|26.023|76.344|5.5|
Ambikapur|23.119|83.195|5.5|
Mandoli|28.703|77.310|5.5|
Satara|17.686|73.993|5.5|
Churu|28.304|74.967|5.5|
Gangapur|26.472|76.717|5.5|
Madhavaram|13.148|80.231|5.5|
Dohad|22.833|74.260|5.5|
Barshi|18.235|75.693|5.5|
Adilabad|19.672|78.536|5.5|
Jhunjhunun|28.126|75.398|5.5|
Jetpur|21.755|70.623|5.5|
Uppal Kalan|17.406|78.559|5.5|
Gudivada|16.435|80.996|5.5|
Baran|25.100|76.517|5.5|
Narmadapuram|22.747|77.727|5.5|
Amreli|21.600|71.212|5.5|
Pudukkottai|10.381|78.821|5.5|
Narasaraopet|16.235|80.049|5.5|
Rishra|22.724|88.346|5.5|
Baripada|21.935|86.729|5.5|
Muktsar|30.474|74.517|5.5|
Azamgarh|26.068|83.184|5.5|
Barnala|30.375|75.549|5.5|
Yelahanka|13.101|77.596|5.5|
Chittorgarh|24.890|74.624|5.5|
Tinsukia|27.489|95.360|5.5|
Khargone|21.823|75.614|5.5|
Baidyabati|22.785|88.326|5.5|
Basti|26.788|82.716|5.5|
Gangavati|15.431|76.529|5.5|
Ambur|12.792|78.716|5.5|
Giridih|24.186|86.309|5.5|
Wardha|20.739|78.598|5.5|
Tadepalligudem|16.815|81.527|5.5|
Chanduasi|28.452|78.783|5.5|
Bagaha|27.099|84.090|5.5|
Achalpur|21.257|77.510|5.5|
Gondal|21.961|70.803|5.5|
Dharashiv|18.182|76.039|5.5|
Port Blair|11.666|92.746|5.5|
Bagalkot|16.187|75.696|5.5|
Suriapet|17.141|79.620|5.5|
Bangaon|23.046|88.831|5.5|
Ashoknagar Kalyangarh|22.864|88.637|5.5|
Deesa|24.256|72.179|5.5|
Navadwip|23.407|88.369|5.5|
Nandurbar|21.367|74.241|5.5|
Sultanpur|26.258|82.073|5.5|
Delhi Cantonment|28.600|77.133|5.5|
Firozpur|30.926|74.613|5.5|
Pandit Deen Dayal Upadhyaya Nagar|25.283|83.120|5.5|
Sehore|23.200|77.083|5.5|
Kanpur Cantonment|26.459|80.375|5.5|
Bansbaria|22.954|88.401|5.5|
Tadpatri|14.908|78.010|5.5|
Jalpaiguri|26.517|88.733|5.5|
Mangalagiri|16.431|80.568|5.5|
Ranebennur|14.622|75.630|5.5|
Khurja|28.254|77.855|5.5|
Kishanganj|26.102|87.955|5.5|
Ponnani|10.767|75.925|5.5|
Hindaun|26.734|77.035|5.5|
Jamalpur|25.313|86.489|5.5|
Nagaur|27.202|73.734|5.5|
Ambala Sadar|30.335|76.863|5.5|
Bhiwadi|28.210|76.861|5.5|
Bundi|25.439|75.637|5.5|
Miryalaguda|16.872|79.562|5.5|
Soyibug|34.077|74.706|5.5|
Jagtial|18.795|78.917|5.5|
Roorkee|29.866|77.891|5.5|
Udgir|18.393|77.118|5.5|
Nagda|23.458|75.418|5.5|
Betul|21.901|77.902|5.5|
Jahanabad|25.214|84.987|5.5|
Kashipur|29.214|78.957|5.5|
Ghazipur|25.583|83.585|5.5|
Amaravati|16.514|80.516|5.5|
Nagapattinam|10.764|79.843|5.5|
Buxar|25.575|83.980|5.5|
Mormugao|15.389|73.815|5.5|
Seoni|22.085|79.550|5.5|
Hinganghat|20.549|78.840|5.5|
Dhamtari|20.707|81.549|5.5|
Chilakalurupet|16.090|80.167|5.5|
Malappuram|11.042|76.082|5.5|
Banswara|23.541|74.442|5.5|
Chirmiri|23.191|82.353|5.5|
Itarsi|22.615|77.762|5.5|
Vasco da Gama|15.396|73.816|5.5|
Gangtok|27.326|88.612|5.5|
Datia|25.673|78.459|5.5|
Phagwara|31.225|75.774|5.5|
Airoli|19.151|72.996|5.5|
Luckeesarai|25.177|86.095|5.5|
Shikohabad|27.108|78.587|5.5|
Kasganj|27.809|78.646|5.5|
Khambhat|22.317|72.619|5.5|
Kohima|25.675|94.111|5.5|
Pandharpur|17.679|75.331|5.5|
Kapurthala Town|31.380|75.381|5.5|
Mahuva|21.090|71.769|5.5|
Silvassa|20.274|72.997|5.5|
Balangir|20.704|83.490|5.5|
Nawada|24.887|85.544|5.5|
Bhilai Charoda|21.223|81.456|5.5|
Shamli|29.450|77.310|5.5|
Jharsuguda|21.855|84.007|5.5|
Sadatpur Gujran|28.728|77.248|5.5|
Chalisgaon|20.458|75.016|5.5|
Villupuram|11.940|79.492|5.5|
Amalner|21.040|75.059|5.5|
Tellicherry|11.748|75.493|5.5|
Manjeri|11.120|76.120|5.5|
Birgaon|21.308|81.628|5.5|
Barmer|25.746|71.392|5.5|
Puth Kalan|28.712|77.079|5.5|
Kuniyamuttur|10.964|76.953|5.5|
Sardarshahr|28.441|74.491|5.5|
Sanand|22.992|72.382|5.5|
Sahibganj|25.244|87.635|5.5|
Paramagudi|9.546|78.591|5.5|
Zerakpur|30.656|76.821|5.5|
Tiruchengode|11.380|77.894|5.5|
Closepet|12.722|77.281|5.5|
Emmiganur|15.772|77.483|5.5|
Vaniyambadi|12.682|78.620|5.5|
Kovilpatti|9.172|77.870|5.5|
Parli Vaijnath|18.851|76.532|5.5|
Mainpuri|27.229|79.029|5.5|
Khamgaon|20.707|76.568|5.5|
Makrana|27.044|74.724|5.5|
Allinagaram|10.027|77.478|5.5|
Gudiyatham|12.946|78.874|5.5|
Dhar|22.594|75.298|5.5|
Baraut|29.102|77.263|5.5|
Kalyani|22.976|88.434|5.5|
Doddaballapura|13.295|77.538|5.5|
Chirala|15.824|80.352|5.5|
Akot|21.096|77.059|5.5|
Gharroli|28.617|77.332|5.5|
Rajpura|30.479|76.593|5.5|
Ballarpur|19.847|79.346|5.5|
Kot Kapura|30.581|74.826|5.5|
Bhandara|21.168|79.649|5.5|
Molarband|28.503|77.314|5.5|
Rayachoti|14.057|78.751|5.5|
Kadayanallur|9.073|77.342|5.5|
Valparai|10.327|76.951|5.5|
Pollachi|10.658|77.008|5.5|
Kavali|14.916|79.994|5.5|
Roha|18.437|73.120|5.5|
Mancherial|18.871|79.429|5.5|
Avaniyapuram|9.882|78.113|5.5|
Muradnagar|28.781|77.499|5.5|
Ankleshwar|21.632|72.990|5.5|
Kadiri|14.112|78.160|5.5|
Shahdol|23.294|81.362|5.5|
Mahoba|25.291|79.875|5.5|
Ramgarh|23.630|85.522|5.5|
Contai|21.780|87.749|5.5|
Sangrur|30.245|75.845|5.5|
Nirmal|19.097|78.344|5.5|
Deoband|29.695|77.680|5.5|
Neyyattinkara|8.399|77.086|5.5|
Tanda|26.550|82.658|5.5|
Jhumri Telaiya|24.435|85.530|5.5|
Aruppukkottai|9.510|78.096|5.5|
Faridkot|30.674|74.756|5.5|
Madgaon|15.275|73.958|5.5|
Velampalaiyam|11.138|77.311|5.5|
Jamui|24.926|86.225|5.5|
Anjar|23.113|70.027|5.5|
Paralakhemundi|18.776|84.095|5.5|
Jharia|23.741|86.415|5.5|
Karaikal|10.917|79.833|5.5|
Kamthi|21.216|79.197|5.5|
Hansi|29.102|75.963|5.5|
Mayiladuthurai|11.104|79.655|5.5|
Anakapalle|17.691|83.004|5.5|
Maduravoyal|13.068|80.163|5.5|
Sarni|22.103|78.172|5.5|
Dausa|26.890|76.336|5.5|
Paradip Garh|20.316|86.609|5.5|
Hingoli|19.715|77.142|5.5|
Baruni|25.475|85.968|5.5|
Jeypore|18.856|82.572|5.5|
Bijnor|29.373|78.136|5.5|
Dhoraji|21.734|70.450|5.5|
Virappanchathiram|11.353|77.713|5.5|
Balaghat|21.816|80.188|5.5|
Udhampur|32.924|75.136|5.5|
Najibabad|29.612|78.343|5.5|
Idaiyarpalaiyam|11.039|76.924|5.5|
Harihar|14.513|75.807|5.5|
Chilla Soroda Bangar|28.596|77.302|5.5|
Sirsilla|18.389|78.810|5.5|
Karauli|26.498|77.028|5.5|
Mansa|29.988|75.402|5.5|
Jangipur|24.470|88.077|5.5|
Gobindgarh|30.671|76.302|5.5|
Saunda|23.665|85.327|5.5|
Maraimalainagar|12.798|80.025|5.5|
Ashoknagar|24.576|77.731|5.5|
Phulwari Sharif|25.578|85.072|5.5|
Mhow|22.559|75.765|5.5|
Malout|30.211|74.482|5.5|
Kadi|23.299|72.334|5.5|
Vijalpor|20.922|72.909|5.5|
Palakollu|16.517|81.730|5.5|
Himatnagar|23.599|72.966|5.5|
Dholka|22.727|72.441|5.5|
Kotkapura|30.582|74.833|5.5|
Bargarh|21.333|83.619|5.5|
Kharghar|19.050|73.070|5.5|
Kairana|29.395|77.205|5.5|
Brajarajnagar|21.817|83.917|5.5|
Kamareddi|18.320|78.342|5.5|
Palwancha|17.582|80.677|5.5|
Manmad|20.253|74.438|5.5|
Srikalahasti|13.755|79.701|5.5|
Kottagudem|17.551|80.618|5.5|
Nawabganj|26.931|81.198|5.5|
Gokak|16.169|74.824|5.5|
Tikamgarh|24.743|78.831|5.5|
Arakkonam|13.084|79.671|5.5|
Araria|26.149|87.513|5.5|
Koch Bihar|26.325|89.445|5.5|
Kharakvasla|18.440|73.775|5.5|
Bhadohi|25.395|82.570|5.5|
Katoya|23.646|88.133|5.5|
Medininagar|24.040|84.066|5.5|
Washim|20.111|77.133|5.5|
Bagbera|22.759|86.190|5.5|
Savarkundla|21.337|71.303|5.5|
Basoda|23.852|77.937|5.5|
Tanuku|16.754|81.681|5.5|
Gurdaspur|32.039|75.403|5.5|
Edattala|10.056|76.385|5.5|
Bodhan|18.662|77.886|5.5|
Balrampur|27.429|82.185|5.5|
Baramula|34.209|74.343|5.5|
Karwar|14.814|74.130|5.5|
Dhulian|24.681|87.954|5.5|
Rabkavi-Banhatti|16.470|75.120|5.5|
Mawana|29.103|77.922|5.5|
Shirpur|21.348|74.880|5.5|
Budge Budge|22.483|88.182|5.5|
Kundla|21.342|71.306|5.5|
Visnagar|23.699|72.552|5.5|
Kannauj|27.055|79.919|5.5|
Khajoori Khas|28.710|77.259|5.5|
Neelankarai|12.950|80.259|5.5|
Nagina|29.444|78.436|5.5|
Badagara|11.598|75.581|5.5|
Fazilka|30.402|74.028|5.5|
Electronic City Phase I|12.855|77.663|5.5|
Ratnagiri|16.992|73.310|5.5|
Keshod|21.303|70.249|5.5|
Konnagar|22.705|88.344|5.5|
Chintamani|13.401|78.052|5.5|
Pammal|12.975|80.135|5.5|
Sindhnur|15.770|76.756|5.5|
Madhubani|26.354|86.072|5.5|
Bodinayakkanur|10.012|77.350|5.5|
Khadki|18.564|73.852|5.5|
Dhrangadhra|22.992|71.468|5.5|
Tezpur|26.633|92.800|5.5|
Srivilliputhur|9.513|77.634|5.5|
Benipur|26.055|86.146|5.5|
Paloncha|17.602|80.705|5.5|
Jaora|23.638|75.127|5.5|
Tura|25.514|90.202|5.5|
Gudur|14.151|79.852|5.5|
Narnaul|28.044|76.108|5.5|
Balotra|25.832|72.240|5.5|
Kharar|30.746|76.647|5.5|
Yadgir|16.770|77.138|5.5|
Harda|22.344|77.095|5.5|
Pilkhua|28.713|77.656|5.5|
Ambajogai|18.733|76.386|5.5|
Kapas Herd|28.526|77.084|5.5|
Bela|25.921|81.996|5.5|
Rabkavi|16.476|75.111|5.5|
Bawana|28.798|77.034|5.5|
Shahabad|27.643|79.940|5.5|
Virudhachalam|11.515|79.328|5.5|
Chandpur|29.135|78.272|5.5|
Kasipalaiyam|11.320|77.710|5.5|
Sikandarabad|28.452|77.700|5.5|
Virudunagar|9.585|77.958|5.5|
Pattukkottai|10.424|79.319|5.5|
Pusad|19.913|77.578|5.5|
Tindivanam|12.234|79.656|5.5|
Chopda|21.246|75.299|5.5|
Taliparamba|12.042|75.359|5.5|
Sangareddi|17.625|78.087|5.5|
Palghar|19.697|72.765|5.5|
Dharapuram|10.738|77.532|5.5|
Payyanur|12.094|75.202|5.5|
Sheopur|25.665|76.696|5.5|
Channapatna|12.651|77.207|5.5|
Koyilandy|11.438|75.693|5.5|
Faridpur|28.210|79.541|5.5|
Barauni|25.471|85.976|5.5|
Krishnagiri|12.519|78.214|5.5|
Sopur|34.287|74.472|5.5|
Rayagada|19.171|83.414|5.5|
Zahirabad|17.681|77.607|5.5|
Khopoli|18.786|73.346|5.5|
Ratangarh|28.081|74.619|5.5|
Markapur|15.735|79.268|5.5|
Kalamassery|10.061|76.326|5.5|
Bolpur|23.663|87.697|5.5|
Panjim|15.496|73.826|5.5|
Ranaghat|23.176|88.567|5.5|
Fatehabad|29.515|75.456|5.5|
Bapatla|15.904|80.467|5.5|
Beypore|11.172|75.806|5.5|
Koppal|15.345|76.155|5.5|
Badvel|14.745|79.063|5.5|
Dadri|28.553|77.554|5.5|
Thenkasi|8.960|77.315|5.5|
Suratgarh|29.322|73.900|5.5|
Auraiya|26.465|79.509|5.5|
Palani|10.450|77.521|5.5|
Nallur|11.100|77.391|5.5|
Chamrajnagar|11.923|76.939|5.5|
Mithepur|28.497|77.319|5.5|
Mangrol|21.123|70.115|5.5|
Basavakalyan|17.874|76.950|5.5|
Pul Pehlad|28.499|77.291|5.5|
Chaibasa|22.550|85.802|5.5|
Tripunittura|9.943|76.333|5.5|
Shajapur|23.426|76.278|5.5|
Mettupalayam|11.300|76.935|5.5|
Sunam|30.129|75.799|5.5|
Bhawanipatna|19.907|83.167|5.5|
Ziauddin Pur|28.709|77.277|5.5|
Jamkhandi|16.505|75.291|5.5|
Basmat|19.329|77.157|5.5|
Taj Pul|28.495|77.306|5.5|
Kayamkulam|9.182|76.501|5.5|
Dharmapuri|12.128|78.158|5.5|
Bisalpur|28.293|79.805|5.5|
Attili|16.700|81.600|5.5|
Cumbum|9.736|77.285|5.5|
Munnar|10.088|77.062|5.5|
Panipat Taraf Makhdum Zadgan|29.416|76.988|5.5|
Nabha|30.376|76.153|5.5|
Bihat|25.425|86.021|5.5|
Samastipur|25.862|85.780|5.5|
Karanja|20.483|77.489|5.5|
Sitamarhi|26.594|85.491|5.5|
Rajsamand|25.071|73.880|5.5|
Malkapur|20.886|76.199|5.5|
Modasa|23.463|73.299|5.5|
Jaisalmer|26.918|70.904|5.5|
Buldana|20.529|76.185|5.5|
Dhenkanal|20.657|85.597|5.5|
Urun-Islampur|17.050|74.267|5.5|
Gopalganj|26.467|84.440|5.5|
Bongaigaon|26.477|90.558|5.5|
Sangamner|19.568|74.212|5.5|
Haveri|14.794|75.404|5.5|
Mannargudi|10.666|79.451|5.5|
Jhalawar|24.596|76.165|5.5|
Tarn Taran|31.452|74.928|5.5|
Siddipet|18.105|78.849|5.5|
Bellampalli|19.056|79.493|5.5|
Barbil|22.102|85.378|5.5|
Koratla|18.822|78.712|5.5|
Rishikesh|30.108|78.293|5.5|
Goyerkata|26.700|89.026|5.5|
Mandamarri|18.965|79.475|5.5|
Puliyankudi|9.175|77.398|5.5|
Palasa|18.773|84.410|5.5|
Gohana|29.138|76.702|5.5|
Pulivendla|14.421|78.225|5.5|
Chengalpattu|12.692|79.977|5.5|
Wadgaon Kolhati|19.843|75.236|5.5|
Ladnun|27.653|74.400|5.5|
Supaul|26.115|86.595|5.5|
Gangarampur|25.401|88.530|5.5|
Ramanathapuram|9.372|78.831|5.5|
Jagraon|30.788|75.474|5.5|
Sinnar|19.845|73.999|5.5|
Kopargaon|19.882|74.476|5.5|
Alipur Duar|26.483|89.523|5.5|
Tandur|17.248|77.577|5.5|
Khatauli|29.278|77.733|5.5|
Viraraghavapuram|13.073|80.108|5.5|
Siuri|23.908|87.528|5.5|
Bina|24.172|78.188|5.5|
Palitana|21.525|71.823|5.5|
Chaumu|27.170|75.722|5.5|
Halol|22.503|73.472|5.5|
Kodar|16.998|79.966|5.5|
Bangarda Chhota|22.744|75.814|5.5|
Tadepalle|16.483|80.600|5.5|
Tirupattur|12.492|78.568|5.5|
Chinnachowk|14.475|78.835|5.5|
Bishnupur|23.074|87.320|5.5|
Amur|18.793|78.277|5.5|
Baheri|28.774|79.497|5.5|
Nawalgarh|27.852|75.274|5.5|
Anaiyur|9.962|78.112|5.5|
Kunnamkulam|10.647|76.067|5.5|
Raghogarh|24.443|77.198|5.5|
Tohana|29.713|75.904|5.5|
Jatani|20.160|85.707|5.5|
Arni|12.668|79.285|5.5|
Chik Ballapur|13.435|77.728|5.5|
Dhubri|26.019|89.986|5.5|
Borsad|22.408|72.898|5.5|
Gadwal|16.235|77.796|5.5|
Piduguralla|16.479|79.886|5.5|
Sheikhpura|25.140|85.841|5.5|
Sirsi|14.621|74.836|5.5|
Nipani|16.399|74.383|5.5|
Kannur|11.868|75.358|5.5|
Bari|26.647|77.616|5.5|
Nokha|27.562|73.471|5.5|
Vinukonda|16.053|79.740|5.5|
Renukut|24.216|83.036|5.5|
Nagari|13.321|79.586|5.5|
Chidambaram|11.399|79.691|5.5|
Dabwali|29.949|74.738|5.5|
Sibsagar|26.984|94.638|5.5|
Narwana|29.599|76.119|5.5|
Okha|22.468|69.070|5.5|
Nani Daman|20.414|72.832|5.5|
Kuchaman|27.147|74.857|5.5|
Nimbahera|24.622|74.680|5.5|
Siddhapur|23.918|72.372|5.5|
Diphu|25.843|93.431|5.5|
Attur|11.594|78.601|5.5|
Rayadrug|14.700|76.852|5.5|
Rath|25.595|79.567|5.5|
Cheruvannur|11.190|75.828|5.5|
Vriddhachalam|11.518|79.324|5.5|
Barh|25.483|85.709|5.5|
Shahada|21.545|74.471|5.5|
Dabra|25.886|78.332|5.5|
Udumalaippettai|10.588|77.248|5.5|
Tiptur|13.256|76.478|5.5|
Sahaswan|28.072|78.751|5.5|
Wanparti|16.367|78.069|5.5|
Sirhind|30.643|76.384|5.5|
Bardoli|21.123|73.112|5.5|
Mokameh|25.397|85.922|5.5|
Arambagh|22.883|87.783|5.5|
Poonamalle|13.049|80.115|5.5|
Keonjhargarh|21.632|85.597|5.5|
Panruti|11.777|79.553|5.5|
Ilkal|15.959|76.114|5.5|
Kiratpur|29.507|78.206|5.5|
Vrindavan|27.581|77.697|5.5|
Kodungallur|10.233|76.195|5.5|
Nedumangad|8.603|77.001|5.5|
Narsimhapur|22.949|79.184|5.5|
Ponnur|16.071|80.549|5.5|
Kathua|32.369|75.525|5.5|
North Lakhimpur|27.235|94.104|5.5|
Masaurhi Buzurg|25.354|85.032|5.5|
Nerkunram|13.062|80.209|5.5|
Shegaon|20.793|76.699|5.5|
Mandideep|23.082|77.533|5.5|
Pachora|20.667|75.353|5.5|
Gobichettipalayam|11.455|77.442|5.5|
Gangoh|29.780|77.263|5.5|
Itanagar|27.087|93.610|5.5|
Jaitpur|28.506|77.330|5.5|
Narasapur|16.434|81.698|5.5|
Dhone|15.395|77.871|5.5|
Rajgarh|28.642|75.386|5.5|
Ullal|12.806|74.861|5.5|
Panna|24.721|80.188|5.5|
Gola Gokarannath|28.078|80.471|5.5|
Gohad|26.433|78.442|5.5|
Wani|20.055|78.953|5.5|
Thiruvarur|10.773|79.637|5.5|
Upleta|21.740|70.283|5.5|
Nuzvid|16.789|80.846|5.5|
Lonavla|18.753|73.406|5.5|
Una|20.823|71.038|5.5|
Sillod|20.303|75.653|5.5|
Sira|13.742|76.904|5.5|
Chikhli|20.350|76.258|5.5|
Jhargram|22.454|86.995|5.5|
Kagaznagar|19.332|79.466|5.5|
Bhatapara|21.735|81.947|5.5|
Kasibugga|18.759|84.416|5.5|
Hasanpur|28.722|78.284|5.5|
Lohardaga|23.433|84.680|5.5|
Jahangirabad|28.405|78.106|5.5|
Sherkot|29.327|78.574|5.5|
Katras|23.798|86.298|5.5|
Macherla|16.476|79.435|5.5|
Naksalbari|26.683|88.220|5.5|
Sankarankovil|9.170|77.541|5.5|
Mulbagal|13.164|78.393|5.5|
Kandukur|15.215|79.904|5.5|
Tiruvalla|9.382|76.575|5.5|
Roshanpura|28.601|76.989|5.5|
Ponnuru|16.065|80.552|5.5|
Kollegal|12.154|77.111|5.5|
Mukandpur|28.739|77.183|5.5|
Unjha|23.804|72.391|5.5|
Chhibramau|27.149|79.501|5.5|
Tilhar|27.963|79.738|5.5|
Lunglei|22.892|92.742|5.5|
Hoskote|13.071|77.798|5.5|
Byasanagar|20.956|86.126|5.5|
Bada Barabil|22.112|85.387|5.5|
Samalkot|17.057|82.176|5.5|
Karimganj|24.869|92.355|5.5|
Bobbili|18.574|83.359|5.5|
Mettur|11.788|77.801|5.5|
Sattenapalle|16.394|80.152|5.5|
Tirurangadi|11.043|75.923|5.5|
Tennala|10.993|75.935|5.5|
Chakradharpur|22.676|85.629|5.5|
Sendhwa|21.686|75.096|5.5|
Talegaon Dabhade|18.735|73.676|5.5|
Hiriyur|13.945|76.617|5.5|
Anjangaon|21.165|77.309|5.5|
Charkhi Dadri|28.592|76.272|5.5|
Ujhani|28.003|79.008|5.5|
Bankra|22.603|88.278|5.5|
Dabhoi|22.183|73.433|5.5|
Teghra|25.490|85.940|5.5|
Obra|24.419|82.988|5.5|
Tiruvallur|13.144|79.909|5.5|
Mandapeta|16.863|81.929|5.5|
Tirur|10.914|75.921|5.5|
Ropar|30.969|76.527|5.5|
Namakkal|11.221|78.165|5.5|
Arcot|12.906|79.319|5.5|
Laharpur|27.708|80.903|5.5|
Viramgam|23.126|72.050|5.5|
Islampur|26.265|88.190|5.5|
Karad|17.289|74.182|5.5|
Yanam|16.733|82.214|5.5|
Abu Road|24.480|72.782|5.5|
Raxaul|26.980|84.851|5.5|
Moonniyur|11.060|75.903|5.5|
Barwani|22.032|74.900|5.5|
Kottayam|9.587|76.521|5.5|
Tiruttangal|9.483|77.833|5.5|
Petlad|22.477|72.800|5.5|
Jalaun|26.145|79.337|5.5|
Periya Semur|11.361|77.690|5.5|
Madhupur|24.274|86.639|5.5|
Dhuri|30.368|75.868|5.5|
Challakere|14.318|76.652|5.5|
Etawa|24.184|78.203|5.5|
Chiplun|17.533|73.509|5.5|
Mandla|22.599|80.371|5.5|
Bhimunipatnam|17.890|83.452|5.5|
Mawlai-Mawiong|25.623|91.882|5.5|
Kavanur|12.996|80.075|5.5|
Pithapuram|17.117|82.253|5.5|
Kandi|23.959|88.040|5.5|
Idappadi|11.586|77.839|5.5|
Sahibabad Daulotpur|28.747|77.115|5.5|
Punganuru|13.367|78.572|5.5|
Ghatal|22.662|87.734|5.5|
Jafarabad|28.679|77.271|5.5|
Sagar|14.165|75.029|5.5|
Sihor|21.711|71.962|5.5|
Mundka|28.680|77.030|5.5|
Deglur|18.548|77.577|5.5|
Madhepura|25.921|86.793|5.5|
Baramati|18.152|74.578|5.5|
Mahasamund|21.107|82.095|5.5|
Sidhi|24.404|81.880|5.5|
Kasaragod|12.498|74.990|5.5|
Garhchiroli|20.181|80.005|5.5|
Puttur|13.442|79.553|5.5|
Jalor|25.346|72.616|5.5|
Samana|30.154|76.199|5.5|
Razampeta|14.195|79.159|5.5|
Wari|21.153|79.008|5.5|
Shella|25.179|91.640|5.5|
Palmaner|13.200|78.747|5.5|
Deolali|19.944|73.834|5.5|
Kanakapura|12.547|77.420|5.5|
Wokha|26.097|94.258|5.5|
Umred|20.854|79.325|5.5|
Kalna|23.219|88.363|5.5|
Pallichal|8.450|77.026|5.5|
Tandoni|10.926|78.094|5.5|
Parvatipuram|18.784|83.426|5.5|
Kotharia|22.234|70.819|5.5|
Ottapalam|10.774|76.378|5.5|
Didwana|27.401|74.575|5.5|
Begampur|28.727|77.067|5.5|
Gaddi Annaram|17.367|78.524|5.5|
Dumraon|25.553|84.151|5.5|
Nerupperichchal|11.161|77.374|5.5|
Jaggaiahpet|16.892|80.096|5.5|
Rampur Hat|24.177|87.783|5.5|
Khanapuram Haveli|17.262|80.168|5.5|
Goalpara|26.177|90.626|5.5|
Tuni|17.359|82.546|5.5|
Laxmangarh|27.823|75.028|5.5|
Shahpur|16.696|76.842|5.5|
Bhongir|17.515|78.886|5.5|
Ullagaram|12.979|80.197|5.5|
Sri Dungargarh|28.096|74.009|5.5|
Ayodhya|26.799|82.205|5.5|
Mubarakpur|26.089|83.291|5.5|
Amalapuram|16.579|82.006|5.5|
Arsikere|13.314|76.257|5.5|
Phaltan|17.991|74.432|5.5|
Ashta|23.018|76.722|5.5|
Sandila|27.070|80.515|5.5|
Vikarabad|17.338|77.904|5.5|
Baruipur|22.365|88.433|5.5|
Choudwar|20.539|85.915|5.5|
Sultanganj|25.238|86.736|5.5|
Mandi Dabwali|29.966|74.700|5.5|
Konch|25.995|79.151|5.5|
Baprola|28.641|77.014|5.5|
Venkatagiri|13.960|79.580|5.5|
Dabhel|20.410|72.883|5.5|
Biswan|27.496|80.996|5.5|
Siruguppa|15.630|76.892|5.5|
Kosi|27.794|77.437|5.5|
Sironj|24.103|77.691|5.5|
Jangaon|17.726|79.152|5.5|
Daudnagar|25.035|84.401|5.5|
Dandeli|15.267|74.617|5.5|
Ramapuram|13.032|80.182|5.5|
Mudhol|16.334|75.283|5.5|
Thodupuzha|9.894|76.722|5.5|
Devakottai|9.947|78.823|5.5|
Arwal|25.243|84.666|5.5|
Kaliyaganj|25.634|88.327|5.5|
Nasirabad|26.305|74.734|5.5|
Khagaul|25.579|85.046|5.5|
Changanacheri|9.442|76.536|5.5|
Shorapur|16.521|76.757|5.5|
Mandvi|22.833|69.352|5.5|
Rajgangpur|22.200|84.583|5.5|
Ozar|20.095|73.928|5.5|
Peranampattu|12.934|78.719|5.5|
Gumla|23.043|84.544|5.5|
Ramnagar|29.392|79.128|5.5|
Vazhakkala|10.012|76.326|5.5|
Shujalpur|23.407|76.710|5.5|
Tirumangalam|9.823|77.984|5.5|
Sidlaghatta|13.389|77.864|5.5|
Khurai|24.044|78.330|5.5|
Hilsa|25.316|85.282|5.5|
Rampura Phul|30.276|75.243|5.5|
Fatwa|25.510|85.305|5.5|
Tundla|27.215|78.237|5.5|
Mannarakkat|10.992|76.464|5.5|
Metpalle|18.847|78.626|5.5|
Naya Gaon|30.775|76.793|5.5|
Repalle|16.018|80.830|5.5|
Hunsur|12.304|76.293|5.5|
Nanjangud|12.118|76.684|5.5|
Forbesganj|26.303|87.266|5.5|
Nithari|28.705|77.053|5.5|
Sunabeda|18.728|82.829|5.5|
Gajraula|28.846|78.240|5.5|
Virapandi|11.062|77.351|5.5|
Dahanu|19.968|72.713|5.5|
Rasipuram|11.460|78.186|5.5|
Salur|18.517|83.205|5.5|
Bhabhua|25.040|83.607|5.5|
Hodal|27.892|77.367|5.5|
Bhadrachalam|17.668|80.889|5.5|
Aonla|28.274|79.165|5.5|
Tirupparangunram|9.882|78.073|5.5|
''',
  'BD': '''
Dhaka|23.710|90.407|6|
Chattogram|22.338|91.832|6|
Gazipur|23.998|90.422|6|
Khulna|22.810|89.564|6|
Rangpur|25.747|89.252|6|
Rajshahi|24.374|88.601|6|
Comilla|23.462|91.185|6|
Pallabi|23.825|90.370|6|
Mirpur Model Thana|23.809|90.361|6|
Mohammadpur|24.898|88.528|6|
Hathazari|22.505|91.813|6|
Bandarban|22.195|92.219|6|
Shibganj|25.001|89.323|6|
Natore|24.411|88.987|6|
Kafrul|23.788|90.374|6|
Tungi|23.892|90.402|6|
Bhatara|23.800|90.450|6|
Savar|23.849|90.250|6|
Narsingdi|23.923|90.718|6|
Nagar Naluakot|24.156|90.773|6|
Bagerhat|22.657|89.791|6|
Brahmanbaria|23.975|91.112|6|
Coxs Bazar|21.440|92.010|6|
Jessore|23.170|89.214|6|
Nagarpur|24.058|89.877|6|
Sylhet|24.899|91.872|6|
Mymensingh|24.756|90.406|6|
Narayanganj|23.614|90.503|6|
Ashuganj City|24.040|91.012|6|
Bogra|24.851|89.371|6|
Dinajpur|25.627|88.638|6|
Karnaphuli|22.691|92.235|6|
Chandpur|23.227|90.654|6|
Motijheel|23.728|90.419|6|
Barishal|22.705|90.370|6|
Saidpur|25.778|88.892|6|
Par Naogaon|24.804|88.949|6|
Pabna|24.006|89.237|6|
Paltan|23.736|90.414|6|
Tangail|24.250|89.917|6|
Jamalpur|24.920|89.948|6|
Puthia|24.365|88.834|6|
Ramna Maidan|23.733|90.400|6|
Nawabganj|24.590|88.274|6|
Kushtia|23.903|89.119|6|
Maijdi|22.867|91.100|6|
Sonargaon|23.650|90.617|6|
Satkhira|22.708|89.072|6|
Sirajganj|24.458|89.708|6|
Tungipara|22.900|89.903|6|
Faridpur|23.606|89.841|6|
Sherpur|25.019|90.018|6|
Rangamati|22.643|92.192|6|
Bhairab Bazar|24.052|90.976|6|
Shahzadpur|24.177|89.599|6|
Bhola|22.688|90.644|6|
Azimpur|23.730|90.385|6|
Kishorganj|24.439|90.783|6|
Bibir Hat|22.683|91.791|6|
Habiganj|24.380|91.413|6|
Madaripur|23.171|90.209|6|
Feni|23.014|91.397|6|
Laksham|23.240|91.121|6|
Ishwardi|24.129|89.066|6|
Sarishabari|24.751|89.831|6|
Netrakona|24.884|90.729|6|
Sunamganj|25.069|91.402|6|
Joypur Hat|25.101|89.027|6|
Manikganj|23.858|90.010|6|
Thakurgaon|26.031|88.470|6|
Palang|23.218|90.351|6|
Lalmonirhat|25.917|89.446|6|
Patuakhali|22.368|90.346|6|
Raipur|23.039|90.768|6|
Lakshmipur|22.944|90.830|6|
Maulavi Bazar|24.489|91.771|6|
Ramganj|23.101|90.850|6|
Narail|23.155|89.495|6|
Pirojpur|22.580|89.975|6|
Dhanmondi|23.740|90.385|6|
Sandwip|22.514|91.455|6|
Satkania|22.076|92.050|6|
Patiya|22.295|91.979|6|
Gopalganj|23.223|90.060|6|
Khagrachhari|23.108|91.970|6|
Chilmari|25.556|89.671|6|
Nageswari|25.968|89.692|6|
Panchagarh|26.333|88.558|6|
Uttar Char Fasson|22.226|90.713|6|
Parbatipur|25.664|88.931|6|
Paotana Hat|25.665|89.503|6|
Burhanuddin|22.495|90.724|6|
Kaliganj|23.410|89.138|6|
Dohar|23.593|90.143|6|
Hajiganj|23.252|90.855|6|
Bhanga|23.392|89.984|6|
Bhatpara Abhaynagar|23.015|89.439|6|
Lalmohan|22.338|90.737|6|
Jhingergacha|23.111|89.091|6|
Mirzapur|24.103|90.098|6|
Sakhipur|24.320|90.169|6|
Teknaf|20.858|92.298|6|
Gaurnadi|22.974|90.224|6|
Kalia|23.043|89.631|6|
Dohazari|22.164|92.073|6|
Bera|24.078|89.633|6|
Mehendiganj|22.823|90.529|6|
Chhagalnaiya|23.025|91.511|6|
Chhatak|25.039|91.670|6|
Nalchiti|22.637|90.272|6|
Bheramara|24.025|88.992|6|
Phultala|22.717|89.512|6|
Dukuria|23.711|90.374|6|
Baniachang|24.519|91.358|6|
Sarankhola|22.310|89.791|6|
Pirgaaj|25.856|88.359|6|
Bajitpur|24.216|90.950|6|
Char Bhadrasan|23.309|90.227|6|
Matuail|23.712|90.460|6|
Gafargaon|24.432|90.558|6|
Badarganj|25.674|89.054|6|
Nabinagar|23.888|90.968|6|
Morrelgonj|22.456|89.856|6|
Kesabpur|22.907|89.220|6|
Bhandaria|22.489|90.063|6|
Mathba|22.286|89.959|6|
Shahbazpur Town|24.053|91.172|6|
Burirchar|22.140|90.206|6|
Raojan|22.535|91.919|6|
Manikchari|22.840|91.841|6|
Muktagacha|24.765|90.257|6|
Taluker Char Doani|22.140|89.941|6|
Srimangal|24.307|91.730|6|
Ayla Patakata|22.217|90.210|6|
Natona|22.051|90.032|6|
Charamaddi|22.642|90.426|6|
''',
  'AF': '''
Kabul|34.528|69.172|4.5|
Herat|34.348|62.200|4.5|
Mazar-e Sharif|36.709|67.111|4.5|
Kandahar|31.613|65.710|4.5|
Jalalabad|34.426|70.452|4.5|
Kunduz|36.729|68.857|4.5|
Ghazni|33.554|68.421|4.5|
Balkh|36.756|66.897|4.5|
Baghlan|36.131|68.708|4.5|
Gardez|33.597|69.226|4.5|
Khost|33.340|69.920|4.5|
Maymana|35.921|64.784|4.5|
Khanabad|36.683|69.113|4.5|
Bazar-e Yakawlang|34.735|66.974|4.5|
Bazarak|35.313|69.515|4.5|
Khulm|36.697|67.698|4.5|
Taloqan|36.736|69.535|4.5|
Bamyan|34.822|67.827|4.5|
Pul-e Khumri|35.945|68.715|4.5|
Shibirghan|36.668|65.753|4.5|
Charikar|35.014|69.171|4.5|
Sar-e Pul|36.215|65.932|4.5|
Zaranj|30.960|61.860|4.5|
Paghman|34.588|68.951|4.5|
Asadabad|34.873|71.147|4.5|
Aibak|36.265|68.016|4.5|
Fayzabad|37.117|70.580|4.5|
Lashkar Gah|31.594|64.372|4.5|
Gereshk|31.821|64.570|4.5|
Farah|32.375|62.116|4.5|
Istalif|34.833|69.078|4.5|
Andkhoy|36.953|65.124|4.5|
Baharak|37.003|70.907|4.5|
Nili|33.722|66.130|4.5|
Ghormach|35.731|63.783|4.5|
Shindand|33.303|62.147|4.5|
Rustaq|37.126|69.830|4.5|
Khan Neshin|30.549|63.789|4.5|
Qarawul|37.220|68.780|4.5|
Jurm|36.865|70.834|4.5|
Nahrin|36.065|69.133|4.5|
Baraki Barak|33.967|68.949|4.5|
Art Khwajah|37.086|69.480|4.5|
Eslam Qaleh|34.667|61.067|4.5|
Karukh|34.481|62.586|4.5|
Mehtar Lam|34.671|70.209|4.5|
Kushk|33.296|61.952|4.5|
Shahrak|34.107|64.305|4.5|
Asmar|35.033|71.358|4.5|
Sang-e Charak|35.850|66.437|4.5|
Khash|31.529|62.791|4.5|
Markaz-e Woluswali-ye Achin|34.126|70.708|4.5|
Jabal os Saraj|35.118|69.238|4.5|
Qarqin|37.419|66.044|4.5|
Fayroz Koh|34.520|65.251|4.5|
Baraki|33.939|68.922|4.5|
''',
  'LK': '''
Colombo|6.935|79.849|5.5|
Dehiwala-Mount Lavinia|6.840|79.871|5.5|
Maharagama|6.848|79.927|5.5|
Jaffna|9.668|80.007|5.5|
Moratuwa|6.773|79.882|5.5|
Negombo|7.208|79.836|5.5|
Pita Kotte|6.891|79.901|5.5|
Sri Jayewardenepura Kotte|6.883|79.907|5.5|
Kandy|7.291|80.634|5.5|
Trincomalee|8.578|81.229|5.5|
Kalmunai|7.409|81.835|5.5|
Galle|6.046|80.210|5.5|
Point Pedro|9.817|80.233|5.5|
Batticaloa|7.710|81.692|5.5|
Katunayaka|7.170|79.888|5.5|
Ambalantota|6.120|81.021|5.5|
Valvedditturai|9.817|80.167|5.5|
Matara|5.949|80.535|5.5|
Battaramulla South|6.896|79.918|5.5|
Dambulla|7.860|80.652|5.5|
Kolonnawa|6.933|79.885|5.5|
Kotikawatta|6.927|79.909|5.5|
Anuradhapura|8.312|80.413|5.5|
Vavuniya|8.751|80.497|5.5|
Beliatta|6.050|80.733|5.5|
Hendala|6.991|79.883|5.5|
Ambalangoda|6.236|80.054|5.5|
Ratnapura|6.686|80.404|5.5|
Badulla|6.980|81.058|5.5|
Pottuvil|6.876|81.827|5.5|
Puttalam|8.036|79.828|5.5|
Devinuwara|5.928|80.589|5.5|
Ampara|7.298|81.682|5.5|
Welisara|7.028|79.901|5.5|
Kalutara|6.583|79.959|5.5|
Bentota|6.426|79.996|5.5|
Matale|7.470|80.622|5.5|
Mannar|8.989|79.878|5.5|
Homagama|6.844|80.002|5.5|
Beruwala|6.479|79.983|5.5|
Panadura|6.713|79.903|5.5|
Mulleriyawa|6.933|79.930|5.5|
Kandana|7.048|79.894|5.5|
Ja Ela|7.074|79.892|5.5|
Wattala|6.989|79.892|5.5|
Mullaittivu|9.268|80.815|5.5|
Kelaniya|6.955|79.922|5.5|
Peliyagoda|6.968|79.884|5.5|
Kurunegala|7.484|80.368|5.5|
Nuwara Eliya|6.971|80.783|5.5|
Chilaw|7.576|79.795|5.5|
Gampola|7.164|80.570|5.5|
Eravur Town|7.778|81.604|5.5|
Hanwella Ihala|6.901|80.085|5.5|
Weligama|5.975|80.430|5.5|
Vakarai|8.133|81.433|5.5|
Kataragama|6.413|81.335|5.5|
Hambantota|6.124|81.118|5.5|
Kegalle|7.252|80.344|5.5|
Hatton|6.892|80.596|5.5|
''',
  'SA': '''
Jeddah|21.490|39.186|3|
Riyadh|24.688|46.722|3|
Makkah|21.427|39.826|3|
Madinah|24.469|39.614|3|
Dammam|26.434|50.103|3|
Sultanah|24.493|39.586|3|
Buraydah|26.326|43.975|3|
Taif|21.270|40.416|3|
Tabuk|28.400|36.572|3|
Hail|27.522|41.691|3|
Najran|17.493|44.128|3|
Al Kharj|24.155|47.335|3|
Khamis Mushait|18.300|42.733|3|
Al Hufuf|25.365|49.588|3|
Al Mubarraz|25.408|49.590|3|
Hafar Al-Batin|28.433|45.971|3|
Thuqbah|26.260|50.205|3|
Al Jubayl|27.017|49.623|3|
Sabya|17.149|42.625|3|
Abha|18.216|42.505|3|
Yanbu|24.090|38.062|3|
Unaizah|26.100|44.000|3|
Khobar|26.279|50.208|3|
Arar|30.975|41.038|3|
Sakakah|29.970|40.206|3|
Az Zulfi|26.299|44.815|3|
Jizan|16.889|42.551|3|
Qurayyat|31.332|37.343|3|
Sabt Alalayah|19.577|41.964|3|
Dhahran|26.289|50.114|3|
Al Qatif|26.565|50.009|3|
Al Bahah|20.013|41.468|3|
Ad Dawadimi|24.508|44.392|3|
Tarut|26.573|50.040|3|
Qalat Bishah|20.001|42.605|3|
Ar Rass|25.869|43.497|3|
Bariq|18.930|41.930|3|
Rabigh|22.799|39.035|3|
Ash Shafa|21.073|40.318|3|
Al Lith|20.148|40.272|3|
Abu Arish|16.969|42.833|3|
Sayhat|26.483|50.048|3|
Turayf|31.672|38.663|3|
King Faisal Military City|28.450|45.967|3|
Ras Tanura|26.707|50.067|3|
Ad Diriyah|24.752|46.539|3|
Al Khafji|28.439|48.491|3|
Baljurashi|19.859|41.557|3|
Al Badai al Wusta|25.985|43.737|3|
Ranyah|21.250|42.848|3|
Safwa|26.650|49.955|3|
Afif|23.907|42.917|3|
Al Bukayriyah|26.139|43.658|3|
Irqah|24.680|46.611|3|
Rahimah|26.708|50.062|3|
Turaif|31.673|38.664|3|
Tubarjal|30.500|38.216|3|
Tayma|27.622|38.539|3|
Ad Dilam|23.991|47.162|3|
Umluj|25.021|37.269|3|
Al Mithnab|25.860|44.222|3|
Al-`Ula|26.609|37.923|3|
Shaqra|25.240|45.251|3|
Hawtah Bani Tamim|23.496|46.878|3|
Fayfa|17.281|43.137|3|
Layla|22.292|46.724|3|
Abqaiq|25.934|49.669|3|
Al Khurmah|21.911|42.031|3|
Turubah|28.258|42.925|3|
Badr Hunayn|23.783|38.790|3|
Thuwal|22.283|39.112|3|
Samitah|16.596|42.944|3|
Al Wajh|26.231|36.465|3|
Al Awwamiyah|26.591|49.980|3|
Damad|17.104|42.782|3|
Haql|29.286|34.947|3|
Riyad al Khabra|26.067|43.553|3|
King Khalid Military City|27.905|45.553|3|
Rumah|25.564|47.164|3|
An Nimas|19.145|42.120|3|
As Sulayyil|20.461|45.578|3|
Al Mashiliyah|17.756|44.468|3|
Turabah|21.214|41.633|3|
Al Jumum|21.620|39.697|3|
Duba|27.351|35.690|3|
At Taraf|25.362|49.728|3|
Qaisumah|28.311|46.127|3|
Mahd adh Dhahab|23.500|40.884|3|
Khulays|22.156|39.320|3|
Inak|26.520|50.027|3|
Sarat Abidah|18.089|43.132|3|
Baqa|27.906|42.389|3|
Al Aqiq|20.650|41.417|3|
Al Khabra|26.072|43.625|3|
Al Battaliyah|25.433|49.633|3|
Al Munayzilah|25.383|49.667|3|
Uyun al Jiwa|26.498|43.631|3|
''',
  'AE': '''
Dubai|25.077|55.309|4|
Abu Dhabi|24.451|54.397|4|
Sharjah|25.334|55.412|4|
Al Ain City|24.192|55.761|4|
Ajman|25.402|55.479|4|
Dayrah|25.271|55.302|4|
Ras Al Khaimah|25.790|55.943|4|
Musaffah|24.359|54.483|4|
Jebel Ali|25.003|55.108|4|
Business Bay|25.185|55.270|4|
Dubai Investments Park|25.008|55.157|4|
International City|25.164|55.410|4|
Dubai Marina|25.085|55.146|4|
Fujairah|25.116|56.341|4|
Al Majaz|25.324|55.388|4|
Warisan|25.167|55.407|4|
Dubai Silicon Oasis|25.120|55.387|4|
Ar Rumaylah|25.403|55.433|4|
Khalifah A City|24.426|54.605|4|
Mohammed Bin Zayed City|24.348|54.554|4|
Hawr al Anz|25.277|55.337|4|
Reef Al Fujairah City|25.145|56.248|4|
Bani Yas City|24.310|54.629|4|
Dubai Festival City|25.222|55.357|4|
Al Karama|25.240|55.301|4|
Zayed City|23.654|53.705|4|
Al Shamkhah City|24.393|54.708|4|
Mirdif|25.224|55.414|4|
Al Warqaa|25.193|55.420|4|
Umm Al Quwain City|25.565|55.555|4|
Al Sajaah|25.315|55.632|4|
Lahbab|25.038|55.591|4|
Nayf|25.271|55.303|4|
Tarif Kalba|25.070|56.331|4|
Al Muteena|25.274|55.323|4|
Al Qusais 1|25.279|55.370|4|
Mankhul|25.246|55.292|4|
As Satwah|25.222|55.275|4|
Khawr Fakkan|25.331|56.342|4|
Jumayra|25.208|55.250|4|
Ar Rashidiyah|25.225|55.389|4|
Kalba|25.051|56.354|4|
Dubai International Financial Centre|25.211|55.278|4|
Dibba Al-Fujairah|25.592|56.262|4|
Al Hamidiyah|25.400|55.529|4|
Dibba Al-Hisn|25.620|56.273|4|
Al Furjan|25.027|55.146|4|
The Palm Jumeirah|25.116|55.135|4|
Ar Ruways|24.110|52.731|4|
Dubai Internet City|25.095|55.162|4|
Al Wasl|25.199|55.256|4|
Al Waheda|25.292|55.338|4|
Adh Dhayd|25.288|55.882|4|
Al Murar al Qadim|25.276|55.307|4|
Halwan|25.346|55.422|4|
Al Badaa|25.225|55.269|4|
Bur Dubai|25.260|55.299|4|
Abu Hayl|25.284|55.332|4|
Al Jurf|25.418|55.508|4|
Al Mizhar First|25.248|55.441|4|
Umm Suqaym|25.155|55.210|4|
Al Safa|25.170|55.233|4|
Hatta|24.801|56.127|4|
Knowledge Village|25.102|55.164|4|
Dubai Sports City|25.039|55.217|4|
Masdar City|24.432|54.616|4|
''',
  'QA': '''
Doha|25.285|51.531|3|
Ar Rayyan|25.292|51.424|3|
Lusail|25.418|51.508|3|
Al Matar al Atiq|25.251|51.556|3|
Al Mansurah|25.268|51.532|3|
Az Zaayin|25.577|51.483|3|
Madinat Khalifah|25.320|51.478|3|
An Najmah|25.267|51.543|3|
Al Unayzah|25.338|51.510|3|
Umm Ghuwaylinah|25.587|51.150|3|
As Sadd|25.286|51.501|3|
Farij Kulayb|25.313|51.493|3|
Farij al Amir|25.287|51.471|3|
Umm Salal Muhammad|25.415|51.406|3|
Muaydhir Rawdat Rashid|25.262|51.397|3|
As Sultah al Jadidah|25.260|51.514|3|
Al Wakrah|25.172|51.603|3|
Ath Thumamah Sabah wa Arbaun|25.239|51.563|3|
Ath Thumamah Sittah wa Arbaun|25.234|51.541|3|
Ath Thumamah Khamsun|25.220|51.553|3|
Nuayjah|25.246|51.532|3|
Al Ghanim|25.280|51.540|3|
Al Khawr|25.684|51.506|3|
Umm Lakhba|25.342|51.471|3|
Al Hilal al Gharbiyah|25.259|51.531|3|
Al Hilal ash Sharqiyah|25.260|51.546|3|
Ad Dawhah al Jadidah|25.277|51.533|3|
''',
  'KW': '''
Al Ahmadi|29.077|48.084|3|
Hawalli|29.333|48.029|3|
As Salimiyah|29.334|48.076|3|
Sabah as Salim|29.257|48.057|3|
Al Farwaniyah|29.277|47.959|3|
Al Fahahil|29.082|48.130|3|
Kuwait City|29.367|47.974|3|
Ar Rumaythiyah|29.312|48.074|3|
Ar Riqqah|29.146|48.095|3|
Salwa|29.296|48.079|3|
Al Manqaf|29.096|48.133|3|
Ar Rabiyah|29.295|47.933|3|
Bayan|29.303|48.049|3|
Al Jahra|29.337|47.658|3|
Al Fintas|29.174|48.121|3|
Janub as Surrah|29.269|47.978|3|
Al Mahbulah|29.145|48.130|3|
Ad Dasmah|29.365|48.001|3|
''',
  'BH': '''
Al Muharraq|26.257|50.612|3|
Manama|26.228|50.586|3|
Madinat Hamad|26.115|50.507|3|
Ar Rifa|26.130|50.555|3|
Sitrah|26.155|50.621|3|
Jidd Hafs|26.219|50.548|3|
Dar Kulayb|26.069|50.504|3|
Madinat Isa|26.174|50.548|3|
''',
  'OM': '''
Muscat|23.584|58.408|4|
Seeb|23.670|58.189|4|
Bawshar|23.578|58.400|4|
Ibri|23.226|56.516|4|
Salalah|17.015|54.092|4|
Saham|24.172|56.889|4|
Rustaq|23.391|57.424|4|
Sohar|24.347|56.709|4|
As Suwayq|23.849|57.439|4|
Barka|23.679|57.886|4|
Samail|23.298|57.953|4|
Al Buraymi|24.251|55.793|4|
Nizwa|22.933|57.533|4|
Sur|22.567|59.529|4|
Qurayyat|23.263|58.920|4|
Bahla|22.979|57.305|4|
Al Khaburah|23.971|57.093|4|
Shinas|24.743|56.467|4|
Sufalat Samail|23.317|58.017|4|
Izki|22.933|57.767|4|
Liwa|24.531|56.563|4|
Ibra|22.691|58.533|4|
Bidbid|23.408|58.128|4|
Badiyah|22.450|58.800|4|
Khasab|26.180|56.248|4|
Adam|22.379|57.527|4|
Yanqul|23.586|56.540|4|
''',
  'TR': '''
Istanbul|41.014|28.950|3|
Ankara|39.920|32.854|3|
Bursa|40.196|29.060|3|
İzmir|38.413|27.138|3|Izmir
Gaziantep|37.059|37.383|3|
Diyarbakır|37.914|40.217|3|Diyarbakir
Adana|36.986|35.325|3|
Kayseri|38.732|35.485|3|
Konya|37.871|32.485|3|
Antalya|36.908|30.696|3|
Esenyurt|41.027|28.677|3|
Eskişehir|39.777|30.521|3|Eskisehir
Çankaya|39.918|32.863|3|Cankaya
Küçükçekmece|40.991|28.771|3|Kucukcekmece
Erzurum|39.909|41.277|3|
Malatya|38.350|38.317|3|
Bağcılar|41.039|28.857|3|Bagcilar
Bahçelievler|41.002|28.860|3|Bahcelievler
Umraniye|41.016|29.125|3|
Mersin|36.812|34.639|3|
Nilüfer|40.214|28.916|3|Nilufer
Van|38.495|43.383|3|
Üsküdar|41.023|29.014|3|Uskudar
Esenler|41.044|28.876|3|
Sancaktepe|41.002|29.232|3|
Karabağlar|38.382|27.132|3|Karabaglar
Batman|37.887|41.132|3|
Muratpaşa|36.892|30.765|3|Muratpasa
Şanlıurfa|37.167|38.794|3|Sanliurfa
Elazığ|38.674|39.223|3|Elazig
Sultangazi|41.107|28.868|3|
Maltepe|40.936|29.155|3|
Beylikdüzü|40.982|28.640|3|Beylikduzu
Antakya|36.207|36.157|3|
Samsun|41.280|36.336|3|
Kahramanmaraş|37.585|36.926|3|Kahramanmaras
Uşak|38.674|29.406|3|Usak
Alanya|36.544|32.000|3|
Ataşehir|40.983|29.117|3|Atasehir
Sultanbeyli|40.961|29.271|3|
Fatih|41.023|28.941|3|
Tarsus|36.918|34.893|3|
Karşıyaka|38.458|27.114|3|Karsiyaka
Konak|38.400|27.100|3|
Aksaray|38.373|34.025|3|
Şişli|41.060|28.987|3|Sisli
Denizli|37.774|29.087|3|
Batikent|39.968|32.731|3|
Adıyaman|37.764|38.276|3|Adiyaman
Adapazarı|40.781|30.403|3|Adapazari
Gebze|40.803|29.431|3|
Zeytinburnu|40.994|28.904|3|
Merkezefendi|37.805|29.042|3|
Çorum|40.549|34.953|3|Corum
Sivas|39.748|37.016|3|
Afyonkarahisar|38.757|30.543|3|
İskenderun|36.587|36.173|3|Iskenderun
Trabzon|41.005|39.727|3|
Manisa|38.612|27.426|3|
Balıkesir|39.649|27.886|3|Balikesir
Ordu|40.978|37.890|3|
Çiğli|38.496|27.070|3|Cigli
Osmaniye|37.074|36.248|3|
Çorlu|41.161|27.801|3|Corlu
Arnavutköy|41.184|28.740|3|Arnavutkoy
İzmit|40.765|29.929|3|Izmit
Düzce|40.839|31.164|3|Duzce
Başakşehir|41.106|28.791|3|Basaksehir
Kırıkkale|39.845|33.506|3|Kirikkale
Kütahya|39.424|29.983|3|Kutahya
Bolu|40.736|31.606|3|
Edirne|41.677|26.556|3|
Karaman|37.181|33.215|3|
Siverek|37.755|39.317|3|
Isparta|37.764|30.552|3|
Gölbaşı|39.790|32.809|3|Golbasi
Büyükçekmece|41.021|28.585|3|Buyukcekmece
Aydın|37.845|27.840|3|Aydin
Ereğli|37.513|34.047|3|Eregli
Viranşehir|37.223|39.755|3|Viransehir
Erzincan|39.739|39.490|3|
Kırşehir|39.146|34.164|3|Kirsehir
Kızıltepe|37.188|40.577|3|Kiziltepe
Çanakkale|40.156|26.413|3|Canakkale
Cizre|37.330|42.185|3|
İnegol|40.078|29.513|3|Inegol
Silifke|36.378|33.934|3|
Mardin|37.313|40.744|3|
Tokat|40.314|36.554|3|
Bingöl|38.885|40.494|3|Bingol
Giresun|40.917|38.387|3|
Kastamonu|41.378|33.775|3|
Derince|40.757|29.815|3|
Karabük|41.205|32.628|3|Karabuk
Ağrı|39.715|43.040|3|Agri
Samandağ|36.080|35.976|3|Samandag
Tekirdağ|40.978|27.511|3|Tekirdag
Rize|41.021|40.522|3|
Nazilli|37.916|28.322|3|
Salihli|38.483|28.148|3|
Amasya|40.653|35.833|3|
Silopi|37.244|42.463|3|
Siirt|37.929|41.941|3|
Kilis|36.716|37.115|3|
Turhal|40.388|36.081|3|
Arsuz|36.413|35.890|3|
Bandırma|40.352|27.977|3|Bandirma
Turgutlu|38.495|27.700|3|
Zonguldak|41.451|31.793|3|
Iğdır|39.924|44.045|3|Igdir
Mustafakemalpaşa|40.038|28.409|3|Mustafakemalpasa
Suruç|36.976|38.425|3|Suruc
Manavgat|36.787|31.441|3|
Soma|39.186|27.609|3|
Kâhta|37.786|38.624|3|Kahta
Ceyhan|37.025|35.818|3|
Burdur|37.720|30.291|3|
Polatlı|39.577|32.141|3|Polatli
Bafra|41.568|35.903|3|
Muğla|37.218|28.366|3|Mugla
Erciş|39.026|43.360|3|Ercis
Kars|40.598|43.085|3|
Niğde|37.966|34.679|3|Nigde
Lüleburgaz|41.402|27.357|3|Luleburgaz
Körfez|40.767|29.783|3|Korfez
Çankırı|40.600|33.615|3|Cankiri
Nusaybin|37.070|41.215|3|
Kozan|37.455|35.816|3|
Yozgat|39.820|34.804|3|
Patnos|39.225|42.857|3|
Akhisar|38.919|27.840|3|
Akçapınar|38.947|38.942|3|Akcapinar
Çerkezköy|41.286|27.999|3|Cerkezkoy
Muş|38.732|41.485|3|Mus
Nizip|37.010|37.794|3|
Fatsa|41.029|37.500|3|
Bartın|41.636|32.337|3|Bartin
Elbistan|38.206|37.198|3|
Hakkâri|37.574|43.741|3|Hakkari
Ünye|41.140|37.289|3|Unye
Midyat|37.419|41.339|3|
Nevşehir|38.625|34.712|3|Nevsehir
Bismil|37.845|40.659|3|
Bilecik|40.142|29.979|3|
Belek|36.863|31.065|3|
Tatvan|38.492|42.283|3|
Yüksekova|37.574|44.287|3|Yuksekova
Yalova|40.655|29.277|3|
Gemlik|40.431|29.160|3|
Kadirli|37.374|36.096|3|
Doğubayazıt|39.547|44.084|3|Dogubayazit
Ayvalık|39.319|26.693|3|Ayvalik
Söke|37.748|27.406|3|Soke
Ardeşen|41.191|40.979|3|Ardesen
Şırnak|37.514|42.454|3|Sirnak
Ödemiş|38.228|27.970|3|Odemis
Silvan|38.137|41.008|3|
Ahlat|38.749|42.480|3|
Akşehir|38.358|31.416|3|Aksehir
Kuşadası|37.860|27.257|3|Kusadasi
Urla|38.323|26.764|3|
Sorgun|39.810|35.186|3|
Çubuk|40.239|33.032|3|Cubuk
Biga|40.228|27.242|3|
Kırıkhan|36.499|36.358|3|Kirikhan
Fethiye|36.640|29.128|3|
Kırklareli|41.735|27.225|3|Kirklareli
Bergama|39.121|27.181|3|
Anamur|36.075|32.837|3|
Reyhanlı|36.268|36.567|3|Reyhanli
Dörtyol|36.839|36.230|3|Dortyol
Gölcük|40.715|29.818|3|Golcuk
Bolvadin|38.711|31.049|3|
Zile|40.303|35.886|3|
Eminönü|41.018|28.971|3|Eminonu
Bozüyük|39.908|30.037|3|Bozuyuk
Menemen|38.608|27.069|3|
Silivri|41.074|28.246|3|
Bitlis|38.401|42.108|3|
Adilcevaz|38.799|42.732|3|
Ergani|38.269|39.754|3|
Erbaa|40.669|36.568|3|
Tavşanlı|39.542|29.499|3|Tavsanli
Orhangazi|40.489|29.309|3|
Seydişehir|37.419|31.845|3|Seydisehir
Merzifon|40.873|35.463|3|
Kavaklı|41.093|28.332|3|Kavakli
Çarşamba|41.199|36.722|3|Carsamba
Torbalı|38.182|27.335|3|Torbali
Merter Keresteciler|41.013|28.886|3|
Güngören Merter|41.007|28.888|3|Gungoren Merter
''',
  'EG': '''
Cairo|30.063|31.250||
Alexandria|31.202|29.916||
Giza|30.009|31.209||
Shubra al Khaymah|30.125|31.251||
Port Said|31.265|32.302||
Suez|29.974|32.526||
Madinat an Nasr|30.067|31.300||
Al Mansurah|31.036|31.381||
Al Mahallah al Kubra|30.971|31.167||
Tanta|30.788|31.002||
Assiut|27.181|31.184||
Al Fayyum|29.310|30.842||
Al Khusus|30.153|31.315||
Esna|25.293|32.554||
Zagazig|30.588|31.502||
Ismailia|30.604|32.272||
Luxor|25.699|32.642||
Kom Ombo|24.477|32.946||
Aswan|24.091|32.899||
6th of October City|29.817|31.050||
Hadaiq al Qubbah|30.088|31.284||
Damanhur|31.034|30.468||
New Cairo|30.030|31.470||
Al Qahirah al Jadidah|30.042|31.444||
Damietta|31.416|31.813||
Rosetta|31.400|30.417||
Minya|28.092|30.758||
Bani Suwayf|29.074|31.098||
Shibin al Kawm|30.553|31.009||
Sohag|26.557|31.695||
Qina|26.164|32.727||
Al Ashir min Ramadan|30.296|31.746||
Halwan|29.841|31.301||
Mallawi|27.733|30.841||
Hurghada|27.257|33.813||
Arish|31.132|33.798||
Kafr ash Shaykh|31.112|30.940||
Bilbeis|30.420|31.562||
Banha|30.460|31.184||
Idku|31.307|30.298||
Marsa Matruh|31.353|27.237||
Al Matariyah|31.183|32.031||
Qalyub|30.179|31.206||
Al Hawamidiyah|29.900|31.250||
Abu Kabir|30.725|31.671||
Mit Ghamr|30.715|31.259||
Akhmim|26.562|31.746||
Girga|26.337|31.893||
Disuq|31.133|30.648||
Samalut|28.312|30.710||
Al-Ubur|30.229|31.481||
Kirdasah|30.031|31.111||
Bilqas|31.215|31.358||
Bush|29.148|31.127||
Tahta|26.769|31.502||
Sinnuris|29.413|30.866||
Kafr ad Dawwar|31.134|30.130||
Al Manzalah|31.158|31.936||
Munuf|30.466|30.932||
Ashmun|30.297|30.976||
As Sinbillawayn|30.883|31.463||
Maghaghah|28.648|30.841||
Manfalut|27.313|30.970||
Faqus|30.728|31.797||
Bani Mazar|28.495|30.805||
Al Fashn|28.823|30.899||
Talkha|31.054|31.378||
Abnub|27.269|31.152||
Zefta|30.714|31.244||
Abu Tij|27.045|31.318||
Dayrut|27.556|30.811||
Tima|26.908|31.435||
Dikirnis|31.089|31.595||
Al Jammaliyah|31.181|31.865||
Al Qusiyah|27.440|30.817||
Minya al Qamh|30.516|31.346||
Ash-Shaykh Zayid|30.020|31.000||
Biba|28.924|30.985||
Al Qurayn|30.616|31.735||
Awsim|30.123|31.136||
Fuwwah|31.204|30.549||
El Shorouk|30.138|31.616||
Al Minshah|26.477|31.804||
Al Badrashayn|29.850|31.267||
Abu Qurqas|27.930|30.838||
Biyala|31.174|31.222||
Samannud|30.962|31.241||
Abu an Numrus|29.950|31.200||
Ibshaway|29.359|30.681||
Qus|25.915|32.763||
Al Qanatir al Khayriyah|30.193|31.137||
Kafr az Zayyat|30.825|30.818||
Al Kharjah|25.451|30.547||
Al-Kharijah|25.250|30.550||
Hawsh Isa|30.913|30.290||
Minyat an Nasr|31.126|31.643||
Matay|28.419|30.779||
Al Khankah|30.210|31.368||
Diyarb Najm|30.754|31.440||
Edfu|24.979|32.877||
Armant|25.620|32.543||
Sirs al Layyanah|30.443|30.970||
Itay al Barud|30.887|30.667||
Juhaynah|26.674|31.497||
Shirbin|31.197|31.524||
Ash Shuhada|30.597|30.899||
Mashtul as Suq|30.361|31.378||
Basyun|30.940|30.813||
Hihya|30.671|31.588||
Itsa|29.238|30.789||
Shibin al Qanatir|30.313|31.320||
Tamiyah|29.476|30.961||
Tala|30.680|30.944||
Madinat as Sadat|30.367|30.509||
Farshut|26.055|32.163||
Al Ghanayim|26.875|31.330||
Al Qanayat|30.619|31.462||
Ihnasya al Madinah|29.090|30.943||
Ad Dilinjat|30.828|30.536||
Al Balyana|26.236|32.004||
Abu al Matamir|30.910|30.174||
Quwaysina|30.565|31.158||
Sumusta al Waqf|28.921|30.854||
Dishna|26.122|32.467||
Ihnasiyah|29.093|31.020||
Al Bajur|30.430|31.037||
Daraw|24.408|32.923||
As Saff|29.565|31.281||
Abu Hummus|31.093|30.314||
Dayr Mawas|27.641|30.850||
Al Burj|31.582|30.981||
Nag Hammadi|26.049|32.241||
As Salihiyah al Jadidah|30.631|31.939||
Nabaruh|31.098|31.303||
Al Hamul|31.311|31.148||
Al Wasitah|29.338|31.206||
Al Badari|26.993|31.416||
Kawm Hamadah|30.761|30.700||
Dumyat al Jadidah|31.435|31.675||
As Sahil|27.063|31.344||
Al Ibrahimiyah|30.719|31.563||
Al Maraghah|26.700|31.605||
Safaga|26.749|33.939||
Izbat Ali as Sayyid|31.157|30.148||
Tukh|30.355|31.201||
Bulaq Abu al Ila|30.060|31.231||
Baltim|31.556|31.089||
Birkat as Sab|30.629|31.082||
Al Husayniyah|30.862|31.918||
''',
  'JO': '''
Amman|31.955|35.945|3|
Zarqa|32.073|36.088|3|
Irbid|32.556|35.850|3|
Russeifa|32.018|36.046|3|
Hayy Khilda|31.992|35.840|3|
Khuraybat as Suq|31.879|35.921|3|
Wadi as Sir|31.954|35.818|3|
Ar Ramtha|32.559|36.008|3|
Suwaylih|32.022|35.844|3|
Ajlun|32.333|35.753|3|
As Salt|32.039|35.727|3|
Aqaba|29.527|35.008|3|
Rukban|33.314|38.703|3|
Marj Al Hamam|31.903|35.846|3|
Madaba|31.716|35.794|3|
Mafraq|32.343|36.208|3|
Az Zulayl|32.121|36.280|3|
Maan|30.196|35.734|3|
Al Jubayhah|32.011|35.898|3|
Sahab|31.870|36.005|3|
Hayy al Quwaysimah|31.910|35.950|3|
Jarash|32.281|35.899|3|
At Tafilah|30.838|35.604|3|
Izra|31.159|35.693|3|
Qir Moav|31.182|35.700|3|
Karak City|31.164|35.762|3|
Judita|32.408|35.708|3|
Al Fuhays|32.005|35.781|3|
Aydun|32.505|35.858|3|
Umm as Summaq|31.885|35.854|3|
Kurayyimah|32.276|35.599|3|
Mahis|31.986|35.770|3|
Anjarah|32.307|35.754|3|
Safi|31.036|35.465|3|
''',
  'IQ': '''
Baghdad|33.341|44.401|3|
Al Mawsil al Jadidah|36.333|43.106|3|
Al Basrah al Qadimah|30.503|47.815|3|
Mosul|36.335|43.119|3|
Erbil|36.191|44.009|3|
Basrah|30.509|47.780|3|
Karbala|32.616|44.025|3|
Sadr City|33.389|44.458|3|
Kirkuk|35.468|44.392|3|
Abu Ghurayb|33.306|44.185|3|
Sulaymaniyah|35.565|45.433|3|
Nasiriyah|31.058|46.257|3|
Najaf|32.026|44.346|3|
Al Hillah|32.464|44.420|3|
Abu al-Kahsib|30.443|47.878|3|
Al Mahmudiyah|33.062|44.366|3|
Dihok|36.866|42.988|3|
Al Amarah|31.836|47.145|3|
Al Diwaniyah|31.993|44.926|3|
Al-Kut|32.513|45.818|3|
Al Madinah|30.963|47.270|3|
Kelar|34.628|45.319|3|
Ramadi|33.421|43.308|3|
Al Fallujah|33.349|43.786|3|
Ash Shatrah|31.409|46.173|3|
Khanaqin|34.348|45.391|3|
Bayji|34.929|43.489|3|
Ash Sharqat|35.517|43.228|3|
Samarra|34.196|43.886|3|
Al Miqdadiyah|33.979|44.937|3|
As Samawah|31.332|45.294|3|
Baqubah|33.754|44.605|3|
Sumayl|36.858|42.848|3|
Simele|36.858|42.850|3|
Khasnahzan|36.201|44.142|3|
Qeładize|36.183|45.130|3|
Al Hindiyah|32.542|44.225|3|
Al Qurnah|31.015|47.434|3|
Baharkah|36.316|44.035|3|
Sinah|36.809|43.039|3|
Az Zubayr|30.392|47.702|3|
Tuz Khurmatu|34.888|44.633|3|
Ranyah|36.255|44.882|3|
Qalat Sukkar|31.863|46.073|3|
An Numaniyah|32.556|45.413|3|
Kufa|32.051|44.440|3|
Umm Qasr|30.036|47.920|3|
Akra|36.734|43.880|3|
Al Faw|29.974|48.473|3|
Al-Musayab|32.779|44.290|3|
Nahiyat al Iskandariyah|32.887|44.346|3|
Zaxo|37.149|42.686|3|
Al-Qasim|32.298|44.683|3|
Al Harithah|30.585|47.761|3|
Soran|36.656|44.542|3|
Hajiawa|36.236|44.795|3|
Al Hayy|32.174|46.043|3|
As Suwayrah|32.926|44.776|3|
Al Qaim|34.393|40.989|3|
Khalis|33.808|44.533|3|
Ash Shamiyah|31.963|44.601|3|
Halabja|35.178|45.986|3|
Al-Hamdaniya|36.271|43.378|3|
Ar Rumaythah|31.528|45.204|3|
Koysinceq|36.083|44.629|3|
Al Aziziyah|32.909|45.064|3|
Jamjamal|35.534|44.834|3|
Tikrit|34.616|43.679|3|
Balad|34.015|44.146|3|
Qalat Salih|31.528|47.294|3|
Pirmam|36.385|44.197|3|
Sinjar|36.321|41.877|3|
Saddat al Hindiyah|32.716|44.279|3|
Afak|32.064|45.247|3|
Shaqlawah|36.404|44.326|3|
Harir|36.551|44.353|3|
Hit|33.637|42.828|3|
Al Mahawil|32.661|44.409|3|
Hadithah|34.137|42.377|3|
Nahiyat Ghammas|31.743|44.620|3|
Kifri|34.690|44.961|3|
Shurash|35.516|44.843|3|
Mandali|33.748|45.555|3|
Batifa|37.175|43.012|3|
Baynjiwayn|35.621|45.949|3|
Anah|34.369|41.982|3|
Ad Dujayl|33.847|44.234|3|
Al-Alam|34.709|43.695|3|
Tallkayf|36.491|43.121|3|
Al Mishkhab|31.804|44.489|3|
Aqrah|36.760|43.894|3|
Ruwandiz|36.611|44.522|3|
Safwan|30.116|47.716|3|
Nahiyat ash Shinafiyah|31.584|44.647|3|
Ar Rutbah|33.037|40.286|3|
Tazah Khurmatu|35.302|44.326|3|
Nahiyat al Fuhud|30.970|46.723|3|
Khalifan|36.609|44.405|3|
Anat al Qadimah|34.469|41.942|3|
Ali al Gharbi|32.462|46.688|3|
Begova|37.237|43.163|3|
Bartalah|36.354|43.381|3|
AlZwya|35.261|43.407|3|
''',
  'IR': '''
Tehran|35.694|51.422|3.5|
Mashhad|36.298|59.606|3.5|
Isfahan|32.652|51.675|3.5|
Karaj|35.833|50.992|3.5|
Tabriz|38.080|46.292|3.5|
Shiraz|29.610|52.531|3.5|
Qom|34.640|50.876|3.5|
Ahvaz|31.319|48.684|3.5|
Kermanshah|34.314|47.065|3.5|
Rasht|37.276|49.589|3.5|
Kerman|30.283|57.079|3.5|
Orumiyeh|37.553|45.076|3.5|
Zahedan|29.496|60.863|3.5|
Hamadan|34.799|48.515|3.5|
Arak|34.095|49.698|3.5|
Yazd|31.897|54.367|3.5|
Eslamshahr|35.552|51.235|3.5|
Ardabil|38.250|48.293|3.5|
Zanjan|36.676|48.496|3.5|
Bandar Abbas|27.186|56.281|3.5|
Sanandaj|35.315|46.999|3.5|
Qazvin|36.269|50.004|3.5|
Khorramshahr|30.441|48.184|3.5|
Khorramabad|33.488|48.356|3.5|
Shahriar|35.659|51.058|3.5|
Qods|35.721|51.109|3.5|
Kashan|33.982|51.428|3.5|
Khomeyni Shahr|32.686|51.536|3.5|
Dezful|32.381|48.406|3.5|
Maragheh|37.392|46.239|3.5|
Sari|36.563|53.060|3.5|
Borujerd|33.897|48.752|3.5|
Qarchak|35.429|51.578|3.5|
Gorgan|36.843|54.444|3.5|
Sabzevar|36.213|57.682|3.5|
Golestan|35.518|51.182|3.5|
Amol|36.470|52.351|3.5|
Pakdasht|35.479|51.683|3.5|
Najafabad|32.635|51.365|3.5|
Abadan|30.339|48.304|3.5|
Varamin|35.324|51.646|3.5|
Neyshabur|36.213|58.796|3.5|
Saveh|35.021|50.357|3.5|
Nazarabad|35.954|50.606|3.5|
Qaem Shahr|36.467|52.868|3.5|
Babol|36.551|52.679|3.5|
Nasim Shahr|35.565|51.163|3.5|
Nasimshahr|35.565|51.158|3.5|
Sirjan|29.451|55.681|3.5|
Khuy|38.550|44.952|3.5|
Birjand|32.866|59.221|3.5|
Bukan|36.521|46.209|3.5|
Bojnurd|37.475|57.329|3.5|
Fardis|35.755|50.997|3.5|
Shahin Shahr|32.858|51.553|3.5|
Malayer|34.302|48.822|3.5|
Piranshahr|36.701|45.141|3.5|
Mahabad|36.763|45.722|3.5|
Bushehr|28.969|50.837|3.5|
Saqqez|36.250|46.273|3.5|
Shahrud|36.418|54.976|3.5|
Bandar-e Mahshahr|30.557|49.189|3.5|
Gonbad-e Kavus|37.250|55.167|3.5|
Marvdasht|29.874|52.803|3.5|
Rafsanjan|30.407|55.994|3.5|
Kamalshahr|35.862|50.874|3.5|
Jahrom|28.500|53.560|3.5|
Ilam|33.637|46.423|3.5|
Marivan|35.518|46.183|3.5|
Andimeshk|32.462|48.354|3.5|
Shahreza|32.009|51.864|3.5|
Miandoab|36.967|46.110|3.5|
Kashmar|35.238|58.466|3.5|
Iranshahr|27.202|60.685|3.5|
Jiroft|28.678|57.741|3.5|
Shahr-e Kord|32.326|50.857|3.5|
Torbat-e Heydariyeh|35.274|59.219|3.5|
Semnan|35.577|53.392|3.5|
Marand|38.433|45.775|3.5|
Behbahan|30.596|50.242|3.5|
Shahr-e Sadra|29.800|52.502|3.5|
Zabol|31.031|61.495|3.5|
Dorud|33.492|49.062|3.5|
Mohammad Shahr|35.763|50.917|3.5|
Izeh|31.830|49.868|3.5|
Bandar-e Anzali|37.473|49.458|3.5|
Shahre Jadide Andisheh|35.680|51.019|3.5|
Andisheh|35.747|51.277|3.5|
Pardis|35.747|51.812|3.5|
Kazerun|29.619|51.654|3.5|
Quchan|37.106|58.510|3.5|
Borazjan|29.270|51.219|3.5|
Baneh|35.998|45.885|3.5|
Chalus|36.655|51.420|3.5|
Baharestan|32.488|51.773|3.5|
Mianeh|37.421|47.715|3.5|
Robat Karim|35.485|51.083|3.5|
Parsabad|39.648|47.917|3.5|
Shushtar|32.050|48.848|3.5|
Lahijan|37.204|50.009|3.5|
Ahar|38.477|47.070|3.5|
Masjed Soleyman|31.936|49.304|3.5|
Shahrak-e Pardisan|34.557|50.802|3.5|
Bam|29.106|58.357|3.5|
Fasa|28.938|53.648|3.5|
Minab|27.131|57.087|3.5|
Parand|35.472|50.975|3.5|
Yasuj|30.668|51.588|3.5|
Dogonbadan|30.359|50.798|3.5|
Behshahr|36.692|53.553|3.5|
Eslamabad-e Gharb|34.109|46.530|3.5|
Mohammadiyeh|36.224|50.182|3.5|
Alvand|36.189|50.064|3.5|
Aligudarz|33.404|49.692|3.5|
Kuhdasht|33.533|47.610|3.5|
Fulad Shahr|32.487|51.397|3.5|
Qorveh|35.166|47.806|3.5|
Tajrish|35.804|51.426|3.5|
Mehestan|35.989|50.745|3.5|
Baghestan|35.647|51.134|3.5|
Shirvan|37.397|57.930|3.5|
Sahand|37.951|46.110|3.5|
Salmas|38.197|44.765|3.5|
Naqadeh|36.955|45.388|3.5|
Bonab|37.340|46.056|3.5|
Bumahen|35.730|51.869|3.5|
Bandar-e Emam Khomeyni|30.437|49.103|3.5|
Khomeyn|33.639|50.080|3.5|
Shush|32.194|48.244|3.5|
Nahavand|34.191|48.374|3.5|
Ramhormoz|31.280|49.604|3.5|
Meshgin Shahr|38.399|47.682|3.5|
Takestan|36.071|49.696|3.5|
Darab|28.752|54.541|3.5|
Abhar|36.147|49.218|3.5|
Khash|28.221|61.216|3.5|
Mobarakeh|32.346|51.502|3.5|
Langarud|37.195|50.153|3.5|
Damghan|36.168|54.343|3.5|
Omidiyeh|30.763|49.702|3.5|
Nurabad|34.073|47.972|3.5|
Firuzabad|28.845|52.572|3.5|
Aran Bidgol|34.058|51.483|3.5|
Baqershahr|35.532|51.405|3.5|
Mahdasht|35.728|50.813|3.5|
Lar|27.683|54.342|3.5|
Meshkin Dasht|35.750|50.944|3.5|
Neka|36.651|53.299|3.5|
Bandar-e Kangan|27.834|52.063|3.5|
Abyek|36.040|50.531|3.5|
Saravan|27.371|62.331|3.5|
Esfarayen|37.076|57.510|3.5|
Abadeh|28.835|53.173|3.5|
Zarand|30.813|56.564|3.5|
Golpayegan|33.454|50.288|3.5|
Torbat-e Jam|35.244|60.623|3.5|
Ardakan|32.310|54.017|3.5|
Salehieh|35.505|51.191|3.5|
Harsin|34.272|47.586|3.5|
Kamyaran|34.795|46.937|3.5|
Borujen|31.965|51.287|3.5|
Dehdasht|30.793|50.565|3.5|
Malard|35.666|50.977|3.5|
Kut-e Abdollah|31.239|48.656|3.5|
Zarrin Shahr|32.391|51.377|3.5|
Asadabad|34.782|48.120|3.5|
Hashtgerd|35.962|50.680|3.5|
Eqbaliyeh|36.231|49.925|3.5|
Javanrud|34.807|46.491|3.5|
Sabbashahr|35.580|51.114|3.5|
Bandar-e Torkaman|36.901|54.072|3.5|
Chenaran|36.645|59.121|3.5|
Pishva|35.308|51.727|3.5|
Ali Abad-e Katul|36.910|54.867|3.5|
Bandar-e Genaveh|29.579|50.517|3.5|
Kahnuj|27.940|57.700|3.5|
Meybod|32.250|54.017|3.5|
Shahr-e Babak|30.116|55.119|3.5|
Takab|36.401|47.113|3.5|
Susangerd|31.564|48.190|3.5|
Kangavar|34.504|47.965|3.5|
Khalkhal|37.618|48.529|3.5|
Oshnaviyeh|37.040|45.098|3.5|
Khorramdarreh|36.208|49.195|3.5|
Tuyserkan|34.551|48.444|3.5|
Bijar|35.867|47.605|3.5|
''',
  'ID': '''
Jakarta|-6.215|106.845|7|
Surabaya|-7.249|112.751|7|
Bekasi|-6.235|106.990|7|
Bandung|-6.922|107.607|7|
Medan|3.583|98.667|7|
Depok|-6.400|106.819|7|
Tangerang|-6.178|106.630|7|
Palembang|-2.917|104.746|7|
Semarang|-6.993|110.421|7|
Makassar|-5.149|119.432|8|
South Tangerang|-6.289|106.718|7|
Batam|1.149|104.025|7|
Jepara|-6.592|110.671|7|
Pekanbaru|0.517|101.442|7|
Bandar Lampung|-5.429|105.261|7|
Bogor|-6.594|106.789|7|
Padang|-0.949|100.354|7|
Malang|-7.980|112.630|7|
Samarinda|-0.492|117.146|8|
Tasikmalaya|-7.327|108.221|7|
Serang|-6.115|106.154|7|
Balikpapan|-1.268|116.829|8|
Pontianak|-0.032|109.325|7|
Situbondo|-7.706|114.010|7|
Denpasar|-8.650|115.217|8|
Banjarmasin|-3.320|114.591|8|
Jambi City|-1.600|103.617|7|
Cimahi|-6.872|107.543|7|
Surakarta|-7.556|110.832|7|
Kupang|-10.171|123.607|8|
Cilegon|-6.014|106.054|7|
Manado|1.482|124.849|8|
Mataram|-8.583|116.117|8|
Jayapura|-2.534|140.718|9|
Bengkulu|-3.800|102.266|7|
Palu|-0.908|119.871|8|
Yogyakarta|-7.801|110.365|7|
Sukabumi|-6.918|106.927|7|
Cibinong|-6.482|106.854|7|
Kendari|-3.978|122.515|8|
Dumai|1.667|101.443|7|
Ambon|-3.696|128.183|9|
Cirebon|-6.706|108.557|7|
Pekalongan|-6.889|109.675|7|
Palangkaraya|-2.208|113.917|7|
Percut|3.625|98.864|7|
Karawang|-6.305|107.320|7|
Kediri|-7.817|112.017|7|
Jember|-8.172|113.700|7|
Tegal|-6.869|109.140|7|
Banjarbaru|-3.441|114.837|8|
Cileungsir|-6.395|106.959|7|
Binjai|3.600|98.485|7|
Pematangsiantar|2.959|99.069|7|
Banda Aceh|5.542|95.333|7|
Pasarkemis|-6.170|106.530|7|
Cilacap|-7.726|109.009|7|
Tarakan|3.313|117.592|8|
Singkawang|0.909|108.985|7|
Padangsidempuan|1.380|99.271|7|
Probolinggo|-7.754|113.216|7|
Toli-Toli|1.040|120.818|8|
Lubuklinggau|-3.295|102.861|7|
Purwokerto|-7.421|109.234|7|
Tanjung Pinang|0.917|104.458|7|
Pangkalpinang|-2.129|106.114|7|
Batu|-7.870|112.528|7|
Bitung|1.441|125.128|8|
Klungkung|-8.533|115.400|8|
Sorong|-0.880|131.261|9|
Citeureup|-6.486|106.882|7|
Pasuruan|-7.645|112.907|7|
Loa Janan|-0.583|117.095|8|
Ternate|0.791|127.384|9|
Banjar|-7.196|107.431|7|
Ciputat|-6.237|106.696|7|
Ciampea|-6.555|106.701|7|
Gorontalo|0.537|123.062|8|
Madiun|-7.630|111.524|7|
Rengasdengklok|-6.159|107.298|7|
Lhokseumawe|5.180|97.151|7|
Sumedang|-6.859|107.916|7|
Salatiga|-7.332|110.493|7|
Sawangan|-6.403|106.774|7|
Bontang|0.132|117.485|8|
Padalarang|-6.838|107.473|7|
Curug|-6.266|106.556|7|
Tanjungbalai|2.967|99.800|7|
Labuan Bajo|-8.496|119.888|8|
Palopo|-2.993|120.197|8|
Pemalang|-6.892|109.383|7|
Langsa|4.468|97.968|7|
Lembang|-6.812|107.618|7|
Singosari|-7.892|112.666|7|
Metro|-5.113|105.307|7|
Purwakarta|-6.557|107.443|7|
Teluknaga|-6.099|106.638|7|
Cianjur|-6.822|107.139|7|
Pamulang|-6.343|106.738|7|
Cikupa|-6.236|106.508|7|
Ungaran|-7.140|110.405|7|
Plumbon|-6.705|108.473|7|
Sampit|-2.531|112.950|7|
Bima|-8.460|118.727|8|
Banjaran|-7.045|107.588|7|
Baubau|-5.463|122.602|8|
Blitar|-8.098|112.168|7|
Parepare|-4.013|119.626|8|
Sunggal|3.576|98.615|7|
Perbaungan|3.568|98.956|7|
Watampone|-4.539|120.328|8|
Astanajapura|-6.802|108.631|7|
Timika|-4.614|136.677|9|
Kisaran|2.985|99.616|7|
Mojokerto|-7.466|112.434|7|
Payakumbuh|-0.216|100.633|7|
Batang|-6.485|110.708|7|
Purwodadi|-7.087|110.916|7|
Sidoarjo|-7.448|112.718|7|
Weru|-6.711|108.504|7|
Subang|-6.570|107.757|7|
Rangkasbitung|-6.359|106.249|7|
Gunungsitoli|1.289|97.614|7|
Baturaja|-4.129|104.167|7|
Adiwerna|-6.938|109.132|7|
Singaraja|-8.112|115.088|8|
Manokwari|-0.863|134.064|9|
Garut|-7.245|107.921|7|
Martapura|-3.411|114.864|8|
Parung|-6.421|106.733|7|
Magelang|-7.471|110.218|7|
Cikampek|-6.420|107.456|7|
Klaten|-7.706|110.606|7|
Jombang|-7.546|112.233|7|
Paseh|-7.068|107.794|7|
Sukawati|-8.491|115.046|8|
Lumajang|-8.133|113.225|7|
Indramayu|-6.326|108.320|7|
Kotamobagu|0.742|124.312|8|
Bukittinggi|-0.309|100.371|7|
Sepatan|-6.119|106.575|7|
Banyuwangi|-8.232|114.358|7|
Tebingtinggi|3.329|99.162|7|
Kedungwuni|-6.970|109.648|7|
Merauke|-8.500|140.406|9|
Soreang|-7.033|107.518|7|
Pamanukan|-6.284|107.811|7|
Lawang|-7.835|112.695|7|
Kuningan|-6.976|108.483|7|
Cileunyi|-6.939|107.753|7|
Kresek|-6.131|106.380|7|
Ciamis|-7.326|108.353|7|
Pelabuhanratu|-6.987|106.551|7|
Pangkalanbuun|-2.683|111.626|7|
Pati|-6.756|111.038|7|
Cikarang|-6.261|107.153|7|
Pare|-7.768|112.198|7|
Arjawinangun|-6.645|108.410|7|
Subulussalam|2.662|97.883|7|
Prabumulih|-3.434|104.231|7|
Tanjung Pandan|-2.734|107.635|7|
Rantauprapat|2.100|99.833|7|
Belawan|3.776|98.683|7|
Sungai Penuh|-2.056|101.391|7|
Sungailiat|-1.854|106.122|7|
Grogol|-7.601|110.819|7|
Negara|-8.357|114.617|8|
Sumedang Utara|-6.850|107.917|7|
Nabire|-3.360|135.501|9|
Dukuhturi|-6.900|109.083|7|
Sumber|-6.760|108.483|7|
Wonosobo|-7.359|109.903|7|
Palimanan|-6.707|108.424|7|
Selong|-8.650|116.532|8|
Pamekasan|-7.157|113.475|7|
Pandeglang|-6.308|106.107|7|
Sibolga|1.740|98.781|7|
Pariaman|-0.619|100.120|7|
Kudus|-6.805|110.841|7|
Caringin|-6.706|106.821|7|
Tual|-5.629|132.752|9|
Cicurug|-6.781|106.782|7|
Kartasura|-7.552|110.738|7|
Klangenan|-6.709|108.440|7|
Maumere|-8.620|122.211|8|
Wonosari|-7.966|110.604|7|
Ende|-8.843|121.662|8|
Bojonegoro|-7.150|111.882|7|
Bangkalan|-7.045|112.735|7|
Kasihan|-7.827|110.329|7|
Bangil|-7.599|112.819|7|
Sintang|0.067|111.500|7|
Sumenep|-7.012|113.860|7|
Margahayukencana|-6.971|107.567|7|
Galesong|-5.317|119.366|8|
Atambua|-9.106|124.892|8|
Muntilan|-7.581|110.293|7|
Kedungwaru|-8.067|111.917|7|
Serpong|-6.317|106.664|7|
Genteng|-8.367|114.150|7|
Gedangan|-7.391|112.727|7|
Ponorogo|-7.869|111.462|7|
Ciranjang-hilir|-6.820|107.257|7|
Tuban|-6.898|112.065|7|
Kebomas|-7.167|112.633|7|
Karangsembung|-6.849|108.642|7|
Tarub|-6.933|109.167|7|
Ubud|-8.510|115.265|8|
Majene|-3.540|118.971|8|
Gresik|-7.154|112.656|7|
Sewon|-7.876|110.359|7|
Kabanjahe|3.100|98.491|7|
Solok|-0.801|100.657|7|
Majalengka|-6.836|108.228|7|
Jatibarang|-6.475|108.315|7|
Sragen|-7.426|111.022|7|
Pagar Alam|-4.025|103.247|7|
Raha|-4.838|122.721|8|
Mertoyudan|-7.520|110.226|7|
Bondowoso|-7.913|113.821|7|
Nganjuk|-7.605|111.903|7|
Tanjung Selor|2.837|117.365|8|
Melati|-7.733|110.367|7|
Nunukan|4.138|117.651|8|
Sokaraja|-7.458|109.288|7|
Gamping Lor|-7.796|110.326|7|
Wamena|-4.096|138.948|9|
Lahat|-3.785|103.543|7|
Polewali|-3.432|119.344|8|
Tulungagung|-8.066|111.903|7|
Ambarawa|-7.263|110.397|7|
Meulaboh|4.144|96.127|7|
Muncar|-8.433|114.333|7|
Bantul|-7.888|110.329|7|
Tulangan Utara|-7.474|112.650|7|
Godean|-7.770|110.294|7|
Sumbawa Besar|-8.493|117.420|8|
Abepura|-2.596|140.632|9|
Slawi|-6.982|109.141|7|
Pecangaan|-6.698|110.711|7|
Kertosono|-7.583|112.100|7|
Boyolali|-7.533|110.596|7|
Sengkang|-4.128|120.030|8|
Lamongan|-7.117|112.417|7|
Baki|-7.613|110.784|7|
Padangpanjang|-0.456|100.405|7|
Weleri|-6.971|110.067|7|
Jatiwangi|-6.734|108.263|7|
Baekrajan|-6.767|110.854|7|
Kota Sambas|1.363|109.301|7|
Purbalingga|-7.388|109.364|7|
Balai Pungut|1.059|101.291|7|
Mendaha|-1.016|103.593|7|
Sleman|-7.716|110.356|7|
Pandak|-7.913|110.294|7|
Barabai|-2.583|115.383|8|
Amuntai|-2.418|115.249|8|
Besuki|-7.734|113.698|7|
Taliwang|-8.745|116.853|8|
Wedi|-7.743|110.579|7|
Cepu|-7.147|111.591|7|
Dompu|-8.537|118.463|8|
Pemangkat|1.167|108.967|7|
Sampang|-7.187|113.239|7|
Tanjungagung|-3.937|103.805|7|
Terbanggi Besar|-4.879|105.218|7|
Dobo|-5.761|134.234|9|
Kepanjen|-8.130|112.573|7|
Blora|-6.970|111.419|7|
Comal|-6.905|109.535|7|
Gombong|-7.607|109.514|7|
Sidikalang|2.749|98.313|7|
Sangkapura|-5.845|112.652|7|
Kawalu|-7.382|108.208|7|
Amahai|-3.340|128.920|9|
Jatiroto|-7.883|111.117|7|
''',
  'MY': '''
Kuala Lumpur|3.141|101.687|8|
Johor Bahru|1.466|103.758|8|
Kampung Baru Subang|3.150|101.533|8|
Petaling Jaya|3.107|101.607|8|
Ipoh|4.584|101.083|8|
Shah Alam|3.085|101.533|8|
Subang Jaya|3.044|101.581|8|
Bukit Rahman Putra|3.217|101.561|8|
Pelentong|1.524|103.824|8|
Malacca|2.196|102.240|8|
Iskandar Puteri|1.393|103.623|8|
Kota Bharu|6.124|102.243|8|
Kuantan|3.808|103.326|8|
Kota Kuala Muda|5.588|100.371|8|
Sungai Petani|5.647|100.488|8|
Selayang Baru Utara|3.255|101.667|8|
Pasir Gudang|1.462|103.905|8|
Mukim Pulai|1.533|103.667|8|
Kota Kinabalu|5.975|116.072|8|
Kampung Larkin Lama|1.502|103.744|8|
Kota Damansara|3.155|101.580|8|
Sandakan|5.840|118.118|8|
Kuala Terengganu|5.330|103.141|8|
Taman Petaling|3.199|101.650|8|
Alor Setar|6.121|100.360|8|
Kampung Kangkar Teberau|1.532|103.755|8|
Kuching|1.550|110.333|8|
Puchong|3.000|101.617|8|
Seremban|2.730|101.938|8|
Tawau|4.245|117.891|8|
Setapak|3.207|101.727|8|
Kluang|2.030|103.317|8|
Muar|2.044|102.569|8|
Miri|4.399|113.992|8|
Kapar|3.133|101.383|8|
Batu Caves|3.238|101.682|8|
Klang|3.037|101.443|8|
Kajang|2.994|101.789|8|
Teluk Intan|4.022|101.021|8|
Kampong Baharu Cheras Batu Sebelas|3.050|101.767|8|
Pasir Mas|6.049|102.140|8|
Paya Terubong|5.373|100.280|8|
Sungai Buloh|3.210|101.561|8|
Bandar Seri Alam|1.504|103.875|8|
Taiping|4.850|100.733|8|
Wangsa Maju|3.201|101.740|8|
Bukit Mertajam|5.363|100.467|8|
Sepang|2.693|101.750|8|
Bandar Sunway|3.069|101.607|8|
Bandar Utama|3.148|101.614|8|
Bukit Jalil|3.049|101.680|8|
Rawang|3.321|101.577|8|
Sibu|2.300|111.817|8|
Kuala Kubu Baharu|3.564|101.658|8|
Kulim|5.365|100.562|8|
Skudai|1.537|103.658|8|
George Town|5.411|100.335|8|
Batu Pahat|1.855|102.933|8|
Sitiawan|4.217|100.700|8|
Bintulu|3.167|113.033|8|
Bercham|4.641|101.139|8|
Setia Alam|3.102|101.456|8|
Bandar Tasik Puteri|3.285|101.474|8|
Bandar Bukit Raja|3.087|101.433|8|
Kampung Pasir Gudang Baru|1.473|103.878|8|
Kampung Sungai Glugur|5.370|100.314|8|
Masai|1.491|103.879|8|
Kampung Sungai Ara|5.327|100.273|8|
Pasir Puteh|5.833|102.400|8|
Cheras|3.108|101.726|8|
Tasek Glugor|5.480|100.498|8|
Bayan Lepas|5.300|100.261|8|
Seri Kembangan|3.033|101.717|8|
Ampang|3.150|101.767|8|
Titiwangsa|3.178|101.703|8|
Bukit Bintang|3.147|101.710|8|
Port Dickson|2.525|101.797|8|
Maran|3.586|102.773|8|
Butterworth|5.399|100.364|8|
Lahad Datu|5.023|118.329|8|
Kuala Krai|5.531|102.199|8|
Perling|1.481|103.684|8|
Ijok|3.317|101.400|8|
Sentul|3.183|101.683|8|
Seri Manjung|4.199|100.670|8|
Bandar Mahkota Cheras|3.054|101.798|8|
Taman Melawati|3.211|101.748|8|
Pagoh|2.150|102.770|8|
Labuan|5.280|115.248|8|
Pendang|5.995|100.479|8|
Bandar Kinrara|3.049|101.642|8|
Kuala Nerus|5.373|103.021|8|
Semenyih|2.952|101.843|8|
Marudi|4.183|114.317|8|
Val Dor|5.252|100.490|8|
Kampung Manjoi|4.619|101.069|8|
Kepong|3.214|101.640|8|
Damansara Damai|3.199|101.592|8|
Kampung Sungai Kajang|3.416|101.173|8|
Cukai|4.250|103.417|8|
Parit Sulung|1.976|102.883|8|
Cyberjaya|2.923|101.657|8|
Putatan|5.926|116.061|8|
Donggongon|5.907|116.101|8|
Keningau|5.338|116.160|8|
Ulu Tiram|1.600|103.817|8|
Taman Senai|1.601|103.642|8|
Bandar Saujana Utama|3.207|101.477|8|
Serendah|3.365|101.604|8|
Segamat|2.515|102.816|8|
Kampung Baru Balakong|3.029|101.747|8|
Yan Besar|5.799|100.373|8|
Tanjong Malim|3.681|101.520|8|
Johor Jaya|1.539|103.809|8|
Perai|5.383|100.383|8|
Taman Senawang Indah|2.691|101.989|8|
Gelang Patah|1.448|103.587|8|
Kangar|6.441|100.199|8|
Kulai|1.656|103.603|8|
Jelutong|5.390|100.319|8|
Jitra|6.268|100.422|8|
Semporna|4.482|118.611|8|
Kempas|1.549|103.697|8|
Seremban 2|2.690|101.908|8|
Parit|4.483|100.917|8|
Kampong Sidam|5.533|100.567|8|
Setia Tropika|1.546|103.718|8|
Putra Heights|2.994|101.573|8|
Ara Damansara|3.119|101.587|8|
Bukit Indah|1.480|103.660|8|
Temerluh|3.451|102.418|8|
Simpang Renggam|1.825|103.311|8|
Kampong Dungun|3.217|101.317|8|
Serian|1.167|110.567|8|
Simpang Empat|4.950|100.633|8|
Kuala Selangor|3.350|101.250|8|
Kampung Bukit Baharu|2.215|102.285|8|
Hulu Langat|3.114|101.814|8|
Bandar Labuan|5.283|115.254|8|
Bukit Tengah|5.346|100.439|8|
Pandamaran|3.011|101.421|8|
Kota Tinggi|1.738|103.900|8|
Bau|1.417|110.150|8|
Padang Serai|5.513|100.554|8|
Putrajaya|2.935|101.691|8|
Sri Petaling|3.069|101.690|8|
Taman Melati|3.221|101.723|8|
Kuchai Lama|3.085|101.691|8|
''',
  'SG': '''
Singapore|1.290|103.850|8|
Ulu Bedok|1.333|103.933|8|
Bedok New Town|1.326|103.942|8|
Sengkang New Town|1.392|103.894|8|
Tampines Estate|1.358|103.940|8|
Jurong Town|1.334|103.723|8|
Tampines New Town|1.349|103.950|8|
Woodlands|1.438|103.789|8|
Jurong West|1.350|103.723|8|
Yishun New Town|1.433|103.831|8|
Hougang New Town|1.357|103.891|8|
Punggol|1.414|103.907|8|
Choa Chu Kang New Town|1.383|103.750|8|
Ang Mo Kio New Town|1.380|103.840|8|
Bukit Batok New Town|1.359|103.764|8|
Bukit Merah Estate|1.284|103.823|8|
Kampong Pasir Ris|1.378|103.932|8|
Bukit Panjang New Town|1.380|103.765|8|
Kembangan|1.322|103.911|8|
Toa Payoh New Town|1.336|103.850|8|
Serangoon|1.363|103.897|8|
Serangoon New Town|1.351|103.871|8|
Geylang|1.320|103.887|8|
Sembawang Estate|1.451|103.829|8|
Queenstown Estate|1.294|103.802|8|
Kallang|1.333|103.867|8|
Clementi Housing Estate|1.316|103.765|8|
Bishan New Town|1.350|103.849|8|
Bukit Timah|1.328|103.791|8|
Jurong East|1.329|103.740|8|
Pasir Ris New Town|1.372|103.948|8|
Novena|1.317|103.844|8|
Matilda Estate|1.399|103.903|8|
''',
  'MA': '''
Casablanca|33.588|-7.611|0|
Rabat|34.013|-6.833|0|
Fes|34.033|-5.000|0|
Tangier|35.767|-5.800|0|
Marrakesh|31.634|-8.000|0|
Sale|34.053|-6.798|0|
Agadir|30.420|-9.598|0|
Meknes|33.894|-5.547|0|
Oujda|34.681|-1.909|0|
Kenitra|34.261|-6.580|0|
Tetouan|35.578|-5.368|0|
Al Hoceima|35.252|-3.937|0|
Temara|33.929|-6.907|0|
Safi|32.299|-9.237|0|
Mohammedia|33.686|-7.383|0|
Khouribga|32.881|-6.906|0|
El Jadida|33.257|-8.509|0|
Beni Mellal|32.337|-6.350|0|
Sale Al Jadida|33.997|-6.740|0|
Ait Melloul|30.342|-9.504|0|
Nador|35.168|-2.934|0|
Dar Bouazza|33.515|-7.817|0|
Taza|34.210|-4.010|0|
Fes al Bali|34.070|-4.955|0|
Settat|33.001|-7.617|0|
Berrechid|33.266|-7.588|0|
Khemisset|33.824|-6.066|0|
Inezgane|30.355|-9.536|0|
Ksar El Kebir|35.000|-5.904|0|
Larache|35.193|-6.156|0|
Guelmim|28.987|-10.057|0|
Khenifra|32.935|-5.662|0|
Berkane|34.920|-2.320|0|
Taourirt|34.407|-2.897|0|
Bouskoura|33.450|-7.652|0|
Al Fqih Ben Calah|32.502|-6.688|0|
Dchira El Jihadia|30.373|-9.548|0|
Oued Zem|32.863|-6.574|0|
El Kelaa des Srarhna|32.051|-7.411|0|
Sidi Slimane|34.265|-5.926|0|
Errachidia|31.931|-4.427|0|
Guercif|34.226|-3.354|0|
Oulad Teima|30.395|-9.209|0|
Ben Guerir|32.241|-7.954|0|
Ouislane|33.914|-5.490|0|
Tiflet|33.895|-6.306|0|
Lqoliaa|30.298|-9.466|0|
Taroudant|30.470|-8.877|0|
Sefrou|33.832|-4.828|0|
Essaouira|31.512|-9.770|0|
Fnidek|35.849|-5.357|0|
Sidi Kacem|34.221|-5.708|0|
Tiznit|29.697|-9.732|0|
Tan-Tan|28.438|-11.103|0|
Ouarzazate|30.919|-6.893|0|
Souk El Arbaa|34.685|-6.003|0|
Youssoufia|32.246|-8.529|0|
Ifrane|33.527|-5.110|0|
Lahraouyine|33.541|-7.528|0|
Martil|35.617|-5.275|0|
Ain Harrouda|33.637|-7.450|0|
Souq Sebt Oulad Nemma|32.297|-6.703|0|
Skhirate|33.853|-7.032|0|
Ouezzane|34.796|-5.578|0|
Benslimane|33.616|-7.122|0|
Beni Enzar|35.260|-2.930|0|
Mdiq|35.683|-5.329|0|
Sidi Bennour|32.652|-8.428|0|
Midelt|32.685|-4.745|0|
Azrou|33.434|-5.221|0|
Tirhanimine|35.236|-3.955|0|
My Drarga|30.377|-9.473|0|
Dakhla|30.411|-9.553|0|
Ain El Aouda|33.803|-6.795|0|
Ben Jerrar|30.262|-9.504|0|
Ad Darwa|33.375|-7.536|0|
Al Aaroui|35.011|-3.009|0|
Kasba Tadla|32.598|-6.268|0|
Bejaad|32.771|-6.392|0|
Sidi Taibi|34.187|-6.682|0|
Jerada|34.310|-2.160|0|
Chefchaouen|35.169|-5.264|0|
Mrirt|33.164|-5.567|0|
Tinghir|31.515|-5.533|0|
El Aioun|34.583|-2.506|0|
Azemmour|33.290|-8.342|0|
Souq Larba al Gharb|34.687|-6.003|0|
Zagora|30.332|-5.838|0|
Ait Ourir|31.565|-7.662|0|
Azilal|31.962|-6.571|0|
Smara|26.738|-11.672|0|
Sidi Yahia El Gharb|34.305|-6.304|0|
Tine Biougra|30.209|-9.379|0|
Taounate|34.537|-4.640|0|
Bouznika|33.789|-7.160|0|
Had Soualem|33.420|-7.852|0|
Imzouren|35.146|-3.851|0|
Zaio|34.943|-2.733|0|
Aourir|30.492|-9.636|0|
El Hajeb|33.688|-5.371|0|
Zeghanghane|35.156|-3.002|0|
Ben Ahmed|33.066|-7.242|0|
Tit Mellil|33.558|-7.486|0|
Mechraa Bel Ksiri|34.574|-5.956|0|
Asilah|35.465|-6.034|0|
Tabount|30.903|-6.916|0|
Laattaouia|31.835|-7.314|0|
Sidi Slimane Echcharaa|34.908|-2.351|0|
Demnate|31.734|-7.005|0|
Arfoud|31.435|-4.233|0|
Bouarfa|32.534|-1.962|0|
Souk et Tnine Jorf el Mellah|34.492|-5.508|0|
Mehdya|34.256|-6.673|0|
Ain Taoujdat|33.936|-5.213|0|
Tamesna|33.818|-6.917|0|
Oadar Temsia|30.365|-9.410|0|
Chichaoua|31.544|-8.763|0|
Tahla|34.050|-4.422|0|
Sabaa Aiyoun|33.903|-5.369|0|
Rich|32.256|-4.502|0|
Missour|33.049|-3.989|0|
Zawyat ech Cheikh|32.644|-5.918|0|
Bouknadel|34.118|-6.739|0|
Ain Attig|33.888|-6.968|0|
Tamansourt|31.755|-8.110|0|
Echemmaia Est|32.081|-8.625|0|
Oulad Barhil|30.640|-8.469|0|
Bir Jdid|33.374|-7.995|0|
Oulad Ayad|32.200|-6.800|0|
Zawyat an Nwacer|33.380|-7.619|0|
Gueznaia|35.702|-5.890|0|
Mediouna|33.452|-7.520|0|
Moulay Ali Cherif|31.282|-4.265|0|
Sidi Ifni|29.380|-10.173|0|
Selouane|35.073|-2.942|0|
Azla|35.553|-5.245|0|
El Gara|33.277|-7.232|0|
Imi-n-Tanout|31.172|-8.847|0|
Sidi Rahal|33.477|-7.936|0|
New Fes|34.055|-5.007|0|
Ras el Ma|33.974|-5.096|0|
Setti Fatma|31.225|-7.678|0|
El Ksiba|32.573|-6.019|0|
El Mansouria|33.746|-7.302|0|
Ahfir|34.954|-2.100|0|
Al Brouj|32.505|-7.192|0|
Imouzzer Kandar|33.729|-5.011|0|
Douar Toulal|33.885|-5.597|0|
Karia Ba Mohamed|34.371|-5.214|0|
Recani|31.283|-4.266|0|
Tata|29.744|-7.973|0|
Sebt Gzoula|32.108|-9.084|0|
Bni Bouayach|35.105|-3.840|0|
Beni Yakhlef|33.684|-7.339|0|
Oulmes|33.426|-6.001|0|
Aoulouz|30.673|-8.181|0|
Asni|31.247|-7.979|0|
Kelaat Mgouna|31.246|-6.133|0|
Mechouar-Kasba|31.601|-7.987|0|
Ribat Al Khayr|33.815|-4.407|0|
Agourai|33.630|-5.580|0|
Tamallalt|31.819|-7.514|0|
Goulmima|31.692|-4.953|0|
Outat Oulad Al Haj|33.345|-3.704|0|
Ain Beni Mathar|34.010|-2.032|0|
Boujniba|32.900|-6.775|0|
Mers El Kheir|33.863|-6.930|0|
Sidi Allal El Bahraoui|34.008|-6.531|0|
Lalla Mimouna|34.846|-6.066|0|
Boumia|32.724|-5.103|0|
El Harhoura|33.945|-6.931|0|
Midar|34.940|-3.533|0|
Driouch|34.977|-3.379|0|
Assa|28.610|-9.430|0|
Amizmiz|31.217|-8.232|0|
Ait Yazza|30.502|-8.799|0|
Ben Taieb|35.044|-3.454|0|
Bou Izakarn|29.177|-9.712|0|
Oulad Tayeb|33.946|-4.995|0|
Aguelmous|33.161|-5.846|0|
''',
  'DZ': '''
Algiers|36.732|3.087|1|
Oran|35.699|-0.636|1|
Constantine|36.365|6.615|1|
Annaba|36.900|7.767|1|
Blida|36.470|2.828|1|
Batna|35.556|6.174|1|
Bab Ezzouar|36.726|3.183|1|
Djelfa|34.673|3.263|1|
Setif|36.191|5.414|1|
Sidi Bel Abbes|35.190|-0.631|1|
Biskra|34.850|5.728|1|
Tebessa|35.404|8.124|1|
El Oued|33.356|6.863|1|
Skikda|36.876|6.909|1|
Tiaret|35.371|1.317|1|
Chlef|36.165|1.335|1|
Bejaia|36.756|5.084|1|
Tlemcen|34.878|-1.315|1|
Ouargla|31.949|5.325|1|
Bechar|31.617|-2.217|1|
Mostaganem|35.931|0.089|1|
Bordj Bou Arreridj|36.074|4.761|1|
El Achir|36.064|4.627|1|
Souk Ahras|36.286|7.951|1|
Medea|36.264|2.754|1|
El Eulma|36.153|5.690|1|
Touggourt|33.111|6.070|1|
Ghardaia|32.491|3.673|1|
Saida|34.830|0.152|1|
Laghouat|33.800|2.865|1|
MSila|35.709|4.537|1|
Jijel|36.821|5.764|1|
Relizane|35.737|0.556|1|
Bordj el Kiffan|36.749|3.192|1|
Guelma|36.462|7.426|1|
Rouiba|36.738|3.281|1|
Ain Beida|35.796|7.393|1|
Khenchela|35.436|7.143|1|
Bou Saada|35.209|4.174|1|
Mascara|35.397|0.140|1|
Baraki|36.667|3.096|1|
Tizi Ouzou|36.712|4.046|1|
Barika|35.389|5.366|1|
Ain Oussera|35.451|2.906|1|
Messaad|34.154|3.503|1|
Aflou|34.113|2.102|1|
Beni Mered|36.524|2.861|1|
El Khroub|36.263|6.694|1|
Maghnia|34.850|-1.728|1|
El Bayadh|33.683|1.019|1|
Hamma Bouziane|36.412|6.596|1|
Tamanghasset|22.785|5.523|1|
Rouissat|31.924|5.350|1|
Khemis Miliana|36.261|2.220|1|
Hassi Bahbah|35.071|3.030|1|
Birkhadem|36.715|3.050|1|
Sougueur|35.186|1.496|1|
Ain Temouchent|35.297|-1.140|1|
Bir el Ater|34.745|8.060|1|
Bouira|36.375|3.902|1|
Adrar|27.874|-0.294|1|
Bir el Djir|35.720|-0.545|1|
Oum el Bouaghi|35.875|7.114|1|
Sidi Aissa|35.885|3.772|1|
Besbes|36.702|7.847|1|
Cheria|35.273|7.752|1|
Tissemsilt|35.607|1.811|1|
Ain MLila|36.037|6.572|1|
Mecheria|33.545|-0.281|1|
Ali Mendjeli|36.246|6.567|1|
Mila|36.450|6.264|1|
Mohammadia|35.589|0.069|1|
Kolea|36.639|2.768|1|
Sig|35.528|-0.194|1|
District of Taher|36.772|5.898|1|
Ech Chettia|36.196|1.255|1|
Ksar el Boukhari|35.889|2.749|1|
Guerara|32.792|4.499|1|
Ouled Djellal|34.430|5.061|1|
Larbaa|36.565|3.154|1|
Arzew|35.850|-0.318|1|
El Menia|30.576|2.884|1|
Boufarik|36.574|2.912|1|
Boudouaou|36.727|3.410|1|
Berrouaghia|36.135|2.911|1|
Ain Touta|35.377|5.900|1|
Oued Rhiou|35.961|0.919|1|
Ain Defla|36.264|1.968|1|
Drean|36.685|7.751|1|
Reghaia|36.736|3.340|1|
Boghni|36.542|3.953|1|
Chelghoum el Aid|36.163|6.167|1|
Assi Bou Nif|35.692|-0.499|1|
Bordj el Bahri|36.791|3.250|1|
Mansoura|34.862|-1.339|1|
En Nedjma|35.648|-0.570|1|
Ksar Chellala|35.212|2.319|1|
Ain Oulmene|35.923|5.296|1|
Tolga|34.722|5.378|1|
''',
  'TN': '''
Tunis|36.819|10.166|1|
Sfax|34.741|10.760|1|
Sousse|35.825|10.637|1|
Sukrah|36.877|10.247|1|
Kairouan|35.678|10.096|1|
Bizerte|37.274|9.874|1|
Sakiet ed Daier|34.794|10.806|1|
El Mourouj|36.714|10.210|1|
Aryanah|36.860|10.193|1|
Gabes|33.881|10.098|1|
Sejoumi|36.756|10.118|1|
Hammamet|36.400|10.617|1|
Sakiet ez Zit|34.802|10.764|1|
Gafsa|34.425|8.784|1|
La Gazelle|36.895|10.186|1|
Monastir|35.778|10.826|1|
La Marsa|36.878|10.325|1|
Msaken|35.729|10.581|1|
Houmt Souk|33.876|10.857|1|
Ben Arous|36.755|10.222|1|
Le Kram|36.836|10.316|1|
Ben Gardane|33.138|11.220|1|
Kasserine|35.168|8.837|1|
Ettadhamen|36.832|10.110|1|
Douar Hicher|36.827|10.090|1|
Zarzis|33.504|11.112|1|
Feriana|34.945|8.568|1|
Rades|36.769|10.275|1|
Le Bardo|36.811|10.135|1|
Medenine|33.355|10.505|1|
Nabeul|36.456|10.738|1|
Tataouine|32.930|10.452|1|
La Mohammedia|36.674|10.156|1|
Oued Lill|36.834|10.041|1|
Korba|36.579|10.859|1|
Skanes|35.775|10.795|1|
El Mgarsa|33.817|10.992|1|
Kelaa Kebira|35.873|10.537|1|
Kelibia|36.848|11.094|1|
Moknine|35.633|10.900|1|
Beja|36.726|9.182|1|
Douane|36.448|10.756|1|
Menzel Bourguiba|37.154|9.786|1|
Mnihla|36.848|10.111|1|
Ksar Hellal|35.648|10.890|1|
Djemmal|35.622|10.757|1|
El Kef|36.174|8.705|1|
Mahdia|35.505|11.062|1|
Jendouba|36.501|8.780|1|
Sidi Bouzid|35.038|9.485|1|
El Hamma|33.892|9.796|1|
La Goulette|36.819|10.306|1|
Fouchana|36.700|10.168|1|
Soliman|36.696|10.492|1|
Jedeida|36.831|9.924|1|
Zouila|35.501|11.061|1|
Kalaa Srira|35.822|10.557|1|
Hammam-Lif|36.729|10.342|1|
El Ain|34.800|10.783|1|
Hammam Sousse|35.861|10.603|1|
Dar Chabanne|36.468|10.752|1|
Teboulba|35.640|10.967|1|
Gremda|34.791|10.721|1|
Boumhel El Bassatine|36.725|10.235|1|
Metlaoui|34.321|8.402|1|
Menzel Temime|36.782|10.988|1|
Ksour Essaf|35.418|10.995|1|
Tozeur|33.920|8.134|1|
Ez Zahra|36.746|10.308|1|
Douz|33.466|9.020|1|
El Ksar|34.399|8.804|1|
La Sebala du Mornag|36.679|10.292|1|
Sidi Abid|34.700|10.695|1|
Mateur|37.040|9.666|1|
Manouba|36.810|10.096|1|
Midoun|33.808|10.992|1|
Borj Cedria|36.697|10.387|1|
Rass el Djebel|37.216|10.125|1|
Siliana|36.085|9.371|1|
Dahmani|35.944|8.828|1|
Tebourba|36.829|9.839|1|
Rhennouch|33.941|10.064|1|
Grombalia|36.599|10.500|1|
Akouda|35.869|10.565|1|
Ar Rudayyif|34.383|8.155|1|
Den Den|36.808|10.111|1|
Kebili|33.704|8.969|1|
Dar el Haj Taieb|34.784|10.744|1|
Megrine|36.769|10.236|1|
El Fahs|36.374|9.907|1|
Ajim|33.726|10.757|1|
Carthage|36.861|10.332|1|
Takelsa|36.783|10.633|1|
Medjez el Bab|36.650|9.612|1|
Sbeitla|35.232|9.123|1|
Ouerdanine|35.690|10.676|1|
La Mornaghia|36.759|10.017|1|
Nefta|33.873|7.878|1|
Menzel Jemil|37.236|9.914|1|
Chebba|35.237|11.115|1|
Beni Khiar|36.469|10.782|1|
El Jem|35.300|10.717|1|
Sahline|35.752|10.711|1|
Moulares|34.489|8.269|1|
Tinja|37.160|9.761|1|
Tabursuq|36.457|9.248|1|
Zaouiet Sousse|35.786|10.627|1|
Zaghouan|36.403|10.143|1|
Metouia|33.959|9.996|1|
Bekalta|35.617|10.995|1|
Tabarka|36.954|8.758|1|
Ghardimaou|36.448|8.441|1|
Tajerouine|35.892|8.553|1|
Menzel Abderhaman|37.237|9.863|1|
Maatmeur|35.752|10.691|1|
Mennzel Bou Zelfa|36.683|10.584|1|
Douar Tindja|37.167|9.750|1|
El Alia|37.169|10.035|1|
Ouardenine|35.709|10.674|1|
Thala|35.572|8.670|1|
Galaat el Andeless|37.063|10.118|1|
Mareth|33.618|10.285|1|
Ezzouhour|35.790|10.583|1|
Chenini Nahal|33.872|10.055|1|
Teboulbou|33.846|10.114|1|
Zeramedine|35.575|10.735|1|
Bembla et Mnara|35.699|10.795|1|
Mahires|34.528|10.501|1|
Kellabine|34.709|11.215|1|
Beni Khalled|36.650|10.590|1|
''',
  'NG': '''
Lagos|6.454|3.395|1|
Kano|12.000|8.517|1|
Ibadan|7.378|3.906|1|
Abuja|9.058|7.495|1|
Port Harcourt|4.777|7.013|1|
Kaduna|10.526|7.439|1|
Benin City|6.338|5.626|1|
Onitsha|6.150|6.786|1|
Aba|5.107|7.367|1|
Maiduguri|11.847|13.157|1|
Ilorin|8.497|4.542|1|
Sokoto|13.063|5.243|1|
Jos|9.928|8.892|1|
Zaria|11.111|7.723|1|
Enugu|6.441|7.499|1|
Warri|5.517|5.750|1|
Oyo|7.854|3.932|1|
Abeokuta|7.156|3.345|1|
Akure|7.253|5.193|1|
Bauchi|10.310|9.844|1|
Agege|6.616|3.333|1|
Katsina|12.991|7.602|1|
Osogbo|7.771|4.557|1|
Ile-Ife|7.482|4.560|1|
Gombe|10.290|11.167|1|
Ajegunle|6.452|3.331|1|
Owerri|5.484|7.033|1|
Calabar|4.959|8.327|1|
Ebute Ikorodu|6.601|3.488|1|
Okene|7.551|6.236|1|
Ikare|7.526|5.753|1|
Yola|9.208|12.481|1|
Uyo|5.051|7.934|1|
Ado-Ekiti|7.623|5.221|1|
Ogbomoso|8.134|4.240|1|
Minna|9.615|6.548|1|
Lekki|6.446|3.477|1|
Bida|9.080|6.010|1|
Makurdi|7.734|8.521|1|
Ondo|7.093|4.835|1|
Umuahia|5.525|7.495|1|
Iseyin|7.970|3.596|1|
Yenagoa|4.927|6.268|1|
Gboko|7.323|9.001|1|
Ijebu Ode|6.819|3.917|1|
Obalende|6.447|3.415|1|
Ilesa|7.628|4.742|1|
Ikeja|6.597|3.342|1|
Akowonjo|6.610|3.310|1|
Alimosho|6.607|3.302|1|
Sapele|5.894|5.677|1|
Efon-Alaaye|7.656|4.922|1|
Owo|7.196|5.587|1|
Ikot Ekpene|5.182|7.715|1|
Ota|6.689|3.232|1|
Iwo|7.635|4.182|1|
Jimeta|9.279|12.458|1|
Atani|6.013|6.748|1|
Aliayabiagba|6.450|3.333|1|
Gusau|12.170|6.664|1|
Mubi|10.269|13.267|1|
Ikire|7.370|4.186|1|
Shagamu|6.848|3.646|1|
Ugep|5.809|8.081|1|
Chakwama|11.560|9.664|1|
Mushin|6.528|3.354|1|
Nnewi|6.020|6.917|1|
Surulere|6.502|3.358|1|
Ise-Ekiti|7.465|5.423|1|
Ila Orangun|8.017|4.904|1|
Saki|8.668|3.394|1|
Oshodi|6.555|3.344|1|
Awka|6.213|7.072|1|
Ijero-Ekiti|7.815|5.067|1|
Inisa|7.849|4.330|1|
Suleja|9.181|7.179|1|
Ede|7.736|4.435|1|
Kisi|9.083|3.852|1|
Shomolu|6.539|3.374|1|
Irewe|6.417|3.141|1|
Gbongan|7.477|4.354|1|
Ejigbo|7.903|4.314|1|
Funtua|11.524|7.312|1|
Igboho|8.838|3.756|1|
Buguma|4.736|6.862|1|
Ikirun|7.913|4.667|1|
Abakaliki|6.325|8.114|1|
Okrika|4.742|7.084|1|
Amaigbo|5.789|7.838|1|
Lafia|8.494|8.515|1|
Gashua|12.874|11.041|1|
Modakeke|7.383|4.260|1|
Bama|11.521|13.690|1|
Ilobu|7.839|4.487|1|
Jalingo|8.894|11.360|1|
Okigwe|5.829|7.351|1|
Offa|8.149|4.721|1|
Esuk Oron|4.803|8.253|1|
Nsukka|6.858|7.396|1|
Nguru|12.877|10.455|1|
Hadejia|12.453|10.041|1|
Ijebu-Igbo|6.972|3.999|1|
Uromi|6.700|6.333|1|
Birnin Kebbi|12.454|4.197|1|
Pindiga|9.984|10.952|1|
Azare|11.675|10.191|1|
Nkpor|6.150|6.830|1|
Ikere-Ekiti|7.497|5.230|1|
Lafiagi|8.853|5.416|1|
Alasia|6.475|3.169|1|
Kontagora|10.403|5.471|1|
Kuje|8.880|7.228|1|
Biu|10.613|12.195|1|
Olupona|7.600|4.193|1|
Lere|10.386|8.573|1|
Wukari|7.871|9.778|1|
Igbo-Ora|7.434|3.288|1|
Emure-Ekiti|7.436|5.459|1|
Isieke|6.382|8.037|1|
Ifo|6.815|3.195|1|
Igede-Ekiti|7.668|5.126|1|
Effium|6.631|8.058|1|
Idanre|7.113|5.116|1|
Potiskum|11.714|11.081|1|
Keffi|8.847|7.874|1|
Makoko|6.496|3.388|1|
Epe|6.584|3.983|1|
Gamboru|12.373|14.207|1|
Ogaminana|7.594|6.218|1|
Ihiala|5.855|6.859|1|
Ipoti|7.874|5.077|1|
Lalupon|7.468|4.066|1|
Ughelli|5.490|6.004|1|
Bende|5.559|7.634|1|
Oke Mesi|7.817|4.917|1|
Kafanchan|9.581|8.293|1|
Ikom|5.967|8.706|1|
Agulu|6.100|7.061|1|
Daura|11.554|11.406|1|
Numan|9.464|12.031|1|
Kagoro|9.608|8.390|1|
Ode|7.790|5.712|1|
Igbo-Ukwu|6.018|7.020|1|
Aramoko-Ekiti|7.705|5.041|1|
Igbara-Odo|7.503|5.063|1|
Ozubulu|5.958|6.853|1|
Aku|6.709|7.318|1|
Oyan|8.050|4.767|1|
Jega|12.223|4.380|1|
Asaba|6.198|6.732|1|
Ohafia-Ifigh|5.615|7.812|1|
Afikpo|5.893|7.935|1|
Apomu|7.352|4.183|1|
Fiditi|7.714|3.917|1|
Orita-Eruwa|7.556|3.441|1|
Eha Amufu|6.659|7.760|1|
Malumfashi|11.789|7.621|1|
Kaura Namoda|12.594|6.586|1|
Enugu-Ukwu|6.171|7.005|1|
Idah|7.113|6.739|1|
Obonoma|4.711|6.791|1|
Agbor|6.254|6.194|1|
Ezza-Ohu|6.441|8.084|1|
Uga|5.936|7.079|1|
Nkwerre|5.759|7.104|1|
Auchi|7.068|6.264|1|
Lokoja|7.797|6.740|1|
Ekpoma|6.743|6.140|1|
Ijebu-Jesa|7.683|4.818|1|
''',
  'GB': '''
London|51.509|-0.126||
Birmingham|52.481|-1.900||
Glasgow|55.865|-4.258||
Manchester|53.481|-2.237||
Sheffield|53.383|-1.466||
Leeds|53.796|-1.548||
Edinburgh|55.952|-3.196||
Liverpool|53.411|-2.978||
Bristol|51.455|-2.597||
Cardiff|51.480|-3.180||
Leicester|52.639|-1.132||
Bradford|53.794|-1.752||
Belfast|54.597|-5.925||
Coventry|52.407|-1.512||
Brent|51.553|-0.302||
Birkenhead|53.393|-3.015||
Nottingham|52.954|-1.150||
Islington|51.536|-0.103||
Reading|51.456|-0.971||
Kingston upon Hull|53.745|-0.335||
Preston|53.763|-2.705||
Swansea|51.621|-3.943||
Newcastle upon Tyne|54.973|-1.614||
Southend-on-Sea|51.538|0.714||
Brighton|50.828|-0.139||
Derby|52.923|-1.477||
Southampton|50.904|-1.404||
Wolverhampton|52.585|-2.123||
Plymouth|50.372|-4.143||
Stoke-on-Trent|53.004|-2.185||
Milton Keynes|52.042|-0.756||
City of Westminster|51.498|-0.136||
Northampton|52.250|-0.883||
Oldham|53.541|-2.118||
Bexley|51.442|0.149||
Luton|51.880|-0.417||
Barking|51.533|0.083||
Archway|51.567|-0.134||
Portsmouth|50.799|-1.091||
Swindon|51.558|-1.781||
Dudley|52.500|-2.083||
Aberdeen|57.144|-2.098||
Sutton|51.350|-0.200||
St Helens|53.450|-2.733||
Ipswich|52.059|1.155||
Wigan|53.543|-2.637||
Croydon|51.383|-0.100||
Warrington|53.393|-2.580||
Walsall|52.585|-1.984||
Mansfield|53.133|-1.200||
Sunderland|54.905|-1.382||
Ilford|51.558|0.073||
Slough|51.509|-0.595||
Bournemouth|50.720|-1.879||
Peterborough|52.574|-0.248||
Oxford|51.752|-1.256||
Newport|51.588|-2.998||
Enfield Town|51.651|-0.085||
York|53.958|-1.083||
Telford|52.677|-2.449||
Poole|50.714|-1.985||
Burnley|53.800|-2.233||
Harrow|51.578|-0.332||
Huddersfield|53.649|-1.784||
Dundee|56.469|-2.975||
Blackburn|53.750|-2.483||
Cambridge|52.200|0.117||
Blackpool|53.817|-3.050||
Basildon|51.568|0.458||
Norwich|52.628|1.298||
Middlesbrough|54.576|-1.235||
Bolton|53.583|-2.433||
Stockport|53.410|-2.158||
High Wycombe|51.629|-0.749||
Gloucester|51.866|-2.243||
Exeter|50.724|-3.528||
Colchester|51.889|0.904||
Tottenham|51.604|-0.068||
Salford|53.488|-2.290||
Newcastle under Lyme|53.000|-2.233||
Solihull|52.414|-1.781||
Watford|51.655|-0.396||
Saint Peters|51.367|1.417||
Crawley|51.113|-0.183||
Burton upon Trent|52.807|-1.643||
Cheltenham|51.900|-2.080||
Rotherham|53.430|-1.357||
Worthing|50.818|-0.375||
Doncaster|53.523|-1.131||
Chesterfield|53.250|-1.417||
Chelmsford|51.736|0.470||
Mendip|51.237|-2.627||
Sutton Coldfield|52.567|-1.817||
Wakefield|53.683|-1.498||
Walthamstow|51.591|-0.021||
Dagenham|51.550|0.167||
Basingstoke|51.262|-1.087||
Maidstone|51.267|0.517||
Bedford|52.135|-0.466||
Woking|51.319|-0.559||
Lincoln|53.227|-0.538||
West Bromwich|52.519|-1.994||
Eastbourne|50.769|0.285||
Worcester|52.189|-2.220||
Bath|51.375|-2.362||
Gillingham|51.389|0.549||
Becontree|51.553|0.129||
Rochdale|53.618|-2.155||
Hemel Hempstead|51.754|-0.450||
Romford|51.575|0.186||
Hayes|51.516|-0.423||
Harlow|51.777|0.112||
Hastings|50.856|0.580||
High Peak|53.368|-1.845||
Darlington|54.524|-1.550||
Stevenage|51.902|-0.203||
Southport|53.646|-3.010||
Chester|53.191|-2.892||
Wembley|51.552|-0.297||
Grays|51.476|0.325||
Harrogate|53.991|-1.537||
Hartlepool|54.686|-1.210||
Nuneaton|52.523|-1.465||
Redditch|52.306|-1.946||
Fulham|51.480|-0.199||
Londonderry County Borough|54.997|-7.309||
Grimsby|53.565|-0.076||
Cannock|52.690|-2.031||
St Albans|51.750|-0.333||
South Shields|54.999|-1.432||
Derry|54.998|-7.309||
Weston-super-Mare|51.346|-2.977||
Halifax|53.717|-1.850||
Edmonton|51.626|-0.058||
Tamworth|52.634|-1.696||
Gosport|50.795|-1.129||
Scunthorpe|53.579|-0.654||
Chatham|51.379|0.528||
Stockton-on-Tees|54.568|-1.319||
Carlisle|54.895|-2.938||
Southall|51.509|-0.371||
Rugby|52.371|-1.264||
Gateshead|54.962|-1.602||
Lisburn|54.523|-6.035||
Paisley|55.832|-4.433||
Putney|51.461|-0.218||
Shrewsbury|52.710|-2.752||
Fylde|53.833|-2.917||
Crewe|53.098|-2.442||
Bracknell|51.414|-0.751||
Battersea|51.475|-0.155||
East Kilbride|55.764|-4.177||
Hove|50.831|-0.167||
Aylesbury|51.817|-0.815||
Canary Wharf|51.505|-0.021||
Purley|51.337|-0.112||
Guildford|51.235|-0.574||
Peckham|51.474|-0.070||
Barnsley|53.550|-1.483||
Lowestoft|52.475|1.752||
Chingford|51.630|0.001||
Maidenhead|51.523|-0.720||
Stafford|52.805|-2.116||
Uxbridge|51.549|-0.482||
Rhondda|51.659|-3.449||
Royal Tunbridge Wells|51.133|0.263||
Wimbledon|51.422|-0.208||
Corby|52.496|-0.689||
Stamford Hill|51.569|-0.073||
Paignton|50.436|-3.568||
Rossendale|53.685|-2.277||
Washington|54.900|-1.517||
Folkestone|51.082|1.167||
Brixton|51.466|-0.107||
Hounslow|51.468|-0.361||
Finchley|51.601|-0.195||
Wrexham|53.047|-2.991||
Ellesmere Port Town|53.279|-2.901||
Torquay|50.462|-3.525||
Cricklewood|51.557|-0.215||
Loughborough|52.767|-1.200||
Taunton|51.015|-3.103||
Waterlooville|50.881|-1.030||
Bognor Regis|50.782|-0.680||
Newtownabbey|54.660|-5.909||
Buckley|53.167|-3.083||
Great Yarmouth|52.608|1.731||
Mitcham|51.403|-0.168||
Feltham|51.446|-0.414||
Margate|51.381|1.386||
Ashford|51.146|0.874||
Sale|53.425|-2.324||
Tonypandy|51.622|-3.455||
Acton|51.509|-0.276||
Scarborough|54.280|-0.404||
Widnes|53.362|-2.734||
Runcorn|53.342|-2.731||
Bury|53.600|-2.300||
Dewsbury|53.691|-1.629||
Bangor|54.661|-5.668||
Beckenham|51.409|-0.025||
Farnborough|51.294|-0.756||
Tynemouth|55.018|-1.426||
Hereford|52.057|-2.715||
Stroud|51.750|-2.200||
Halesowen|52.449|-2.049||
Chelsea|51.488|-0.169||
Craigavon|54.447|-6.387||
Wallasey|53.423|-3.065||
Littlehampton|50.811|-0.541||
Streatham|51.429|-0.132||
Bootle|53.467|-3.017||
Bebington|53.350|-3.017||
Kidderminster|52.388|-2.250||
Morley|53.740|-1.599||
Stourbridge|52.456|-2.143||
Livingston|55.903|-3.523||
Castlereagh|54.574|-5.885||
Kettering|52.398|-0.726||
Wellingborough|52.303|-0.694||
Barrow in Furness|54.111|-3.228||
South Croydon|51.362|-0.094||
Canterbury|51.279|1.080||
Dunfermline|56.072|-3.459||
Huyton|53.411|-2.839||
Leytonstone|51.569|0.008||
Barry|51.400|-3.284||
Meikle Earnock|55.750|-4.033||
Hamilton|55.767|-4.033||
Sittingbourne|51.341|0.733||
Macclesfield|53.260|-2.126||
Gravesend|51.442|0.371||
Eastleigh|50.967|-1.350||
Smethwick|52.493|-1.967||
Braintree|51.878|0.553||
Weymouth|50.614|-2.460||
Brentwood|51.621|0.306||
Esher|51.370|-0.367||
Dunstable|51.886|-0.523||
Morecambe|54.068|-2.861||
Redhill|51.240|-0.170||
Welwyn Garden City|51.802|-0.207||
Horsham|51.063|-0.328||
Dartford|51.447|0.214||
Staines|51.431|-0.506||
Royal Leamington Spa|52.285|-1.520||
Hinckley|52.539|-1.376||
Clacton-on-Sea|51.790|1.156||
Cumbernauld|55.947|-3.991||
Kirkcaldy|56.117|-3.160||
Bletchley|51.993|-0.735||
Yeovil|50.942|-2.632||
Keighley|53.868|-1.907||
''',
  'US': '''
New York City, NY|40.714|-74.006||
Los Angeles, CA|34.052|-118.244||
Brooklyn, NY|40.650|-73.950||
Chicago, IL|41.850|-87.650||
Queens, NY|40.681|-73.837||
Houston, TX|29.763|-95.363||
Phoenix, AZ|33.448|-112.074|-7|
Philadelphia, PA|39.952|-75.164||
San Antonio, TX|29.424|-98.494||
Manhattan, NY|40.783|-73.966||
San Diego, CA|32.716|-117.165||
The Bronx, NY|40.850|-73.866||
Dallas, TX|32.783|-96.807||
Jacksonville, FL|30.332|-81.656||
Fort Worth, TX|32.725|-97.321||
San Jose, CA|37.339|-121.895||
Austin, TX|30.267|-97.743||
Columbus, OH|39.961|-82.999||
Charlotte, NC|35.227|-80.843||
Indianapolis, IN|39.768|-86.158||
San Francisco, CA|37.775|-122.419||
Seattle, WA|47.606|-122.332||
Denver, CO|39.739|-104.985||
Washington, DC|38.895|-77.036||
Nashville, TN|36.166|-86.784||
Oklahoma City, OK|35.468|-97.516||
El Paso, TX|31.759|-106.487||
Boston, MA|42.358|-71.060||
Portland, OR|45.523|-122.676||
Detroit, MI|42.331|-83.046||
Las Vegas, NV|36.175|-115.137||
New South Memphis, TN|35.087|-90.057||
Memphis, TN|35.150|-90.049||
Louisville, KY|38.254|-85.759||
Baltimore, MD|39.290|-76.612||
South Boston, MA|42.333|-71.049||
Albuquerque, NM|35.084|-106.651||
Milwaukee, WI|43.039|-87.906||
Tucson, AZ|32.222|-110.926|-7|
Fresno, CA|36.748|-119.772||
Sacramento, CA|38.582|-121.494||
Atlanta, GA|33.749|-84.388||
Miami, FL|25.774|-80.194||
Omaha, NE|41.256|-95.940||
Raleigh, NC|35.772|-78.639||
Kansas City, MO|39.100|-94.579||
Long Beach, CA|33.767|-118.189||
Mesa, AZ|33.422|-111.823|-7|
Staten Island, NY|40.562|-74.140||
Colorado Springs, CO|38.834|-104.821||
Virginia Beach, VA|36.853|-75.978||
Oakland, CA|37.804|-122.271||
Tampa, FL|27.948|-82.458||
Tulsa, OK|36.154|-95.993||
Minneapolis, MN|44.980|-93.264||
Wichita, KS|37.692|-97.338||
Arlington, TX|32.736|-97.108||
Bakersfield, CA|35.373|-119.019||
Cleveland, OH|41.499|-81.695||
New Orleans, LA|29.955|-90.075||
Aurora, CO|39.729|-104.832||
Honolulu, HI|21.307|-157.858|-10|
Anaheim, CA|33.835|-117.915||
West Raleigh, NC|35.787|-78.664||
Orlando, FL|28.538|-81.379||
Lexington, KY|37.989|-84.478||
Riverside, CA|33.953|-117.396||
Corpus Christi, TX|27.801|-97.396||
Lexington-Fayette, KY|38.050|-84.459||
Cincinnati, OH|39.127|-84.514||
Santa Ana, CA|33.746|-117.868||
Stockton, CA|37.958|-121.291||
Pittsburgh, PA|40.441|-79.996||
Saint Paul, MN|44.944|-93.093||
Lincoln, NE|40.800|-96.667||
Anchorage, AK|61.218|-149.900||
Meads, KY|38.413|-82.709||
Henderson, NV|36.040|-114.982||
Greensboro, NC|36.073|-79.792||
Plano, TX|33.020|-96.699||
Newark, NJ|40.736|-74.172||
Madison, WI|43.073|-89.401||
St. Louis, MO|38.627|-90.198||
Chula Vista, CA|32.640|-117.084||
Toledo, OH|41.664|-83.555||
Jersey City, NJ|40.728|-74.078||
Reno, NV|39.530|-119.814||
Chandler, AZ|33.306|-111.841|-7|
Fort Wayne, IN|41.131|-85.129||
Buffalo, NY|42.886|-78.878||
Durham, NC|35.994|-78.899||
St. Petersburg, FL|27.771|-82.679||
Irvine, CA|33.669|-117.823||
Laredo, TX|27.506|-99.508||
Lubbock, TX|33.578|-101.855||
Gilbert, AZ|33.353|-111.789|-7|
Tri-Cities, WA|46.245|-119.196||
Winston-Salem, NC|36.100|-80.244||
Glendale, AZ|33.539|-112.186|-7|
Norfolk, VA|36.847|-76.285||
Hialeah, FL|25.858|-80.278||
Garland, TX|32.913|-96.639||
Scottsdale, AZ|33.509|-111.899|-7|
Irving, TX|32.814|-96.949||
Boise, ID|43.614|-116.203||
Chesapeake, VA|36.819|-76.275||
North Las Vegas, NV|36.199|-115.118||
Fremont, CA|37.548|-121.989||
Spokane, WA|47.660|-117.429||
Baton Rouge, LA|30.443|-91.187||
Upper West Side, NY|40.787|-73.975||
Richmond, VA|37.554|-77.460||
Paradise, NV|36.097|-115.147||
Tacoma, WA|47.253|-122.444||
Jamaica, NY|40.691|-73.806||
San Bernardino, CA|34.108|-117.290||
Salt Lake City, UT|40.761|-111.891||
Huntsville, AL|34.730|-86.586||
Des Moines, IA|41.601|-93.609||
Fontana, CA|34.092|-117.435||
Modesto, CA|37.639|-120.997||
Rochester, NY|43.155|-77.616||
Maryvale, AZ|33.502|-112.178|-7|
Arlington, VA|38.881|-77.104||
Oxnard, CA|34.197|-119.177||
Columbus, GA|32.461|-84.988||
Worcester, MA|42.263|-71.802||
Moreno Valley, CA|33.938|-117.231||
Little Rock, AR|34.746|-92.290||
Fayetteville, NC|35.053|-78.878||
Huntington Beach, CA|33.660|-117.999||
Tallahassee, FL|30.438|-84.281||
Yonkers, NY|40.930|-73.898||
Glendale, CA|34.143|-118.255||
Cypress, TX|29.969|-95.697||
Aurora, IL|41.761|-88.320||
Amarillo, TX|35.222|-101.831||
Akron, OH|41.081|-81.519||
Vancouver, WA|45.639|-122.661||
Birmingham, AL|33.521|-86.802||
Montgomery, AL|32.367|-86.300||
Grand Rapids, MI|42.963|-85.668||
Peoria, AZ|33.581|-112.237|-7|
Providence, RI|41.824|-71.413||
Knoxville, TN|35.961|-83.921||
Sunrise Manor, NV|36.211|-115.073||
Grand Prairie, TX|32.746|-96.998||
Shreveport, LA|32.525|-93.750||
Brownsville, TX|25.902|-97.497||
Overland Park, KS|38.982|-94.671||
Newport News, VA|36.980|-76.430||
Mobile, AL|30.694|-88.043||
Fort Lauderdale, FL|26.122|-80.143||
Santa Clarita, CA|34.392|-118.543||
Chattanooga, TN|35.046|-85.310||
East Flatbush, NY|40.654|-73.930||
Spring Valley, NV|36.108|-115.245||
Santa Rosa, CA|38.440|-122.714||
Eugene, OR|44.052|-123.087||
Tempe, AZ|33.415|-111.909|-7|
Oceanside, CA|33.196|-117.379||
Salem, OR|44.943|-123.035||
Garden Grove, CA|33.774|-117.941||
Rancho Cucamonga, CA|34.106|-117.593||
Cape Coral, FL|26.563|-81.950||
East New York, NY|40.667|-73.882||
Sioux Falls, SD|43.544|-96.728||
Ontario, CA|34.063|-117.651||
Fort Collins, CO|40.585|-105.084||
Springfield, MO|37.215|-93.298||
Hollywood, CA|34.098|-118.327||
Elk Grove, CA|38.409|-121.372||
Clarksville, TN|36.530|-87.359||
Pembroke Pines, FL|26.003|-80.224||
Deer Valley, AZ|33.684|-112.135|-7|
Murfreesboro, TN|35.846|-86.390||
Port Saint Lucie, FL|27.294|-80.350||
Corona, CA|33.875|-117.566||
McKinney, TX|33.198|-96.615||
Lancaster, CA|34.698|-118.137||
Cary, NC|35.792|-78.781||
Alexandria, VA|38.805|-77.047||
Tempe Junction, AZ|33.414|-111.943|-7|
Palmdale, CA|34.579|-118.116||
Hayward, CA|37.669|-122.081||
Salinas, CA|36.678|-121.656||
Sunnyvale, CA|37.369|-122.036||
Frisco, TX|33.151|-96.824||
Springfield, MA|42.101|-72.590||
East Chattanooga, TN|35.065|-85.249||
Pasadena, TX|29.691|-95.209||
Jackson, MS|32.299|-90.185||
Pomona, CA|34.055|-117.752||
Kansas City, KS|39.114|-94.627||
Washington Heights, NY|40.850|-73.935||
Lakewood, CO|39.705|-105.081||
Escondido, CA|33.119|-117.086||
Astoria, NY|40.772|-73.930||
Hollywood, FL|26.011|-80.149||
Borough Park, NY|40.634|-73.997||
Valencia, CA|34.444|-118.610||
Rockford, IL|42.271|-89.094||
East Hampton, VA|37.037|-76.332||
Joliet, IL|41.525|-88.083||
Savannah, GA|32.084|-81.100||
Paterson, NJ|40.917|-74.172||
Bridgeport, CT|41.179|-73.189||
Naperville, IL|41.786|-88.147||
Gainesville, FL|29.652|-82.325||
Mesquite, TX|32.767|-96.599||
Syracuse, NY|43.048|-76.147||
Torrance, CA|33.836|-118.341||
Surprise, AZ|33.631|-112.333|-7|
Metairie Terrace, LA|29.979|-90.164||
Columbia, SC|34.001|-81.035||
Pasadena, CA|34.148|-118.145||
Orange, CA|33.788|-117.853||
Fullerton, CA|33.870|-117.925||
Killeen, TX|31.117|-97.728||
McAllen, TX|26.203|-98.230||
Bellevue, WA|47.610|-122.201||
Metairie, LA|29.984|-90.153||
Hampton, VA|37.030|-76.345||
Miramar, FL|25.987|-80.232||
Van Nuys, CA|34.187|-118.449||
West Valley City, UT|40.692|-112.001||
Dayton, OH|39.759|-84.192||
Olathe, KS|38.881|-94.819||
Warren, MI|42.490|-83.013||
Thornton, CO|39.868|-104.972||
Carrollton, TX|32.954|-96.890||
Charleston, SC|32.776|-79.933||
Midland, TX|31.997|-102.078||
Waco, TX|31.549|-97.147||
Sterling Heights, MI|42.580|-83.030||
Denton, TX|33.215|-97.133||
Cedar Rapids, IA|42.008|-91.644||
New Haven, CT|41.308|-72.928||
Roseville, CA|38.752|-121.288||
Visalia, CA|36.330|-119.292||
Coral Springs, FL|26.271|-80.271||
Thousand Oaks, CA|34.171|-118.838||
Columbia, MO|38.952|-92.334||
Elizabeth, NJ|40.664|-74.211||
Stamford, CT|41.053|-73.539||
Concord, CA|37.978|-122.031||
Norman, OK|35.223|-97.439||
Alhambra, AZ|33.498|-112.134|-7|
Athens, GA|33.961|-83.378||
Kent, WA|47.381|-122.235||
Simi Valley, CA|34.269|-118.781||
East Los Angeles, CA|34.024|-118.172||
Santa Clara, CA|37.354|-121.955||
Sunset Park, NY|40.645|-74.012||
Topeka, KS|39.048|-95.678||
Abilene, TX|32.449|-99.733||
Koreatown, CA|34.058|-118.301||
Sheepshead Bay, NY|40.591|-73.945||
Amherst, NY|42.978|-78.800||
Victorville, CA|34.536|-117.291||
Vallejo, CA|38.104|-122.257||
Lafayette, LA|30.224|-92.020||
Chico, CA|39.728|-121.837||
North Stamford, CT|41.138|-73.543||
Hartford, CT|41.764|-72.685||
Berkeley, CA|37.872|-122.273||
West Palm Beach, FL|26.715|-80.053||
Allentown, PA|40.608|-75.490||
Evansville, IN|37.975|-87.556||
Palm Bay, FL|28.034|-80.589||
Fargo, ND|46.877|-96.790||
Clearwater, FL|27.966|-82.800||
Independence, MO|39.091|-94.416||
Billings, MT|45.783|-108.501||
Ann Arbor, MI|42.278|-83.741||
El Monte, CA|34.069|-118.028||
Harlem, NY|40.808|-73.945||
Westminster, CO|39.837|-105.037||
Round Rock, TX|30.508|-97.679||
Wilmington, NC|34.236|-77.946||
East Harlem, NY|40.795|-73.942||
Arvada, CO|39.803|-105.087||
Beaumont, TX|30.086|-94.102||
Provo, UT|40.234|-111.659||
Peoria, IL|40.694|-89.589||
Carlsbad, CA|33.158|-117.351||
Odessa, TX|31.846|-102.368||
Springfield, IL|39.802|-89.644||
Downey, CA|33.940|-118.133||
Elmhurst, NY|40.736|-73.878||
Costa Mesa, CA|33.641|-117.919||
Miami Gardens, FL|25.942|-80.246||
North Peoria, IL|40.718|-89.584||
Fairfield, CA|38.249|-122.040||
Lansing, MI|42.733|-84.556||
Bushwick, NY|40.694|-73.919||
Gravesend, NY|40.598|-73.965||
Rochester, MN|44.022|-92.470||
Elgin, IL|42.037|-88.281||
West Jordan, UT|40.610|-111.939||
Inglewood, CA|33.962|-118.353||
Tuscaloosa, AL|33.210|-87.569||
Richardson, TX|32.948|-96.730||
Lowell, MA|42.633|-71.316||
East Independence, MO|39.096|-94.355||
Gresham, OR|45.498|-122.431||
Antioch, CA|38.005|-121.806||
Cambridge, MA|42.375|-71.106||
High Point, NC|35.956|-80.005||
Manchester, NH|42.996|-71.455||
Temecula, CA|33.494|-117.148||
Murrieta, CA|33.554|-117.214||
Centennial, CO|39.579|-104.877||
Richmond, CA|37.936|-122.348||
Corona, NY|40.747|-73.860||
Pueblo, CO|38.254|-104.609||
Pearland, TX|29.564|-95.286||
Waterbury, CT|41.558|-73.052||
Greeley, CO|40.423|-104.709||
West Covina, CA|34.069|-117.939||
Enterprise, NV|36.025|-115.242||
North Charleston, SC|32.855|-79.975||
Everett, WA|47.979|-122.202||
College Station, TX|30.628|-96.334||
Pompano Beach, FL|26.238|-80.125||
South Fulton, GA|33.593|-84.673||
Norwalk, CA|33.902|-118.082||
Boulder, CO|40.015|-105.271||
Broken Arrow, OK|36.053|-95.791||
Daly City, CA|37.706|-122.462||
Sandy Springs, GA|33.924|-84.379||
Burbank, CA|34.181|-118.309||
Green Bay, WI|44.519|-88.020||
Santa Maria, CA|34.953|-120.436||
Universal City, CA|34.139|-118.353||
Wichita Falls, TX|33.914|-98.493||
Lakeland, FL|28.039|-81.950||
Clovis, CA|36.825|-119.703||
Lewisville, TX|33.046|-96.994||
Tyler, TX|32.351|-95.301||
El Cajon, CA|32.795|-116.963||
San Mateo, CA|37.563|-122.326||
Brandon, FL|27.938|-82.286||
Rialto, CA|34.106|-117.370||
Davenport, IA|41.524|-90.578||
Edison, NJ|40.519|-74.412||
Hillsboro, OR|45.523|-122.990||
Las Cruces, NM|32.312|-106.778||
South Bend, IN|41.683|-86.250||
Albany, NY|42.653|-73.756||
New Bedford, MA|41.635|-70.927||
Vista, CA|33.200|-117.243||
Davie, FL|26.063|-80.233||
Chinatown, CA|37.797|-122.409||
Renton, WA|47.483|-122.217||
Roanoke, VA|37.271|-79.941||
San Angelo, TX|31.464|-100.437||
Kenosha, WI|42.585|-87.821||
Clinton Township, MI|42.587|-82.920||
Columbia, MD|39.240|-76.839||
Erie, PA|42.129|-80.085||
Portsmouth Heights, VA|36.821|-76.369||
Richmond Hill, NY|40.700|-73.831||
Alief, TX|29.711|-95.596||
Spring Hill, FL|28.477|-82.525||
Compton, CA|33.896|-118.220||
League City, TX|29.507|-95.095||
Flint, MI|43.013|-83.687||
Allen, TX|33.103|-96.671||
Dorchester, MA|42.297|-71.075||
Mission Viejo, CA|33.600|-117.672||
Vacaville, CA|38.357|-121.988||
Ventura, CA|34.278|-119.293||
Highlands Ranch, CO|39.554|-104.969||
Lawton, OK|34.609|-98.390||
Beaverton, OR|45.487|-122.804||
South Gate, CA|33.955|-118.212||
Portsmouth, VA|36.835|-76.298||
Sparks, NV|39.535|-119.753||
Yuma, AZ|32.725|-114.624|-7|
Brockton, MA|42.083|-71.018||
Dearborn, MI|42.322|-83.176||
Federal Way, WA|47.322|-122.313||
Lees Summit, MO|38.911|-94.382||
Asheville, NC|35.601|-82.554||
Spokane Valley, WA|47.673|-117.239||
Fordham, NY|40.859|-73.898||
Livonia, MI|42.368|-83.353||
Roswell, GA|34.023|-84.362||
Orem, UT|40.297|-111.695||
Fall River, MA|41.701|-71.155||
Lawrence, KS|38.972|-95.235||
The Woodlands, TX|30.158|-95.489||
West Albany, NY|42.683|-73.778||
Yakima, WA|46.602|-120.506||
Quincy, MA|42.253|-71.002||
Flatbush, NY|40.652|-73.959||
Hesperia, CA|34.426|-117.301||
Carson, CA|33.831|-118.282||
Boca Raton, FL|26.359|-80.083||
Santa Monica, CA|34.019|-118.491||
San Marcos, CA|33.143|-117.166||
Boyle Heights, CA|34.034|-118.205||
Plantation, FL|26.134|-80.232||
Lynn, MA|42.467|-70.949||
Miami Beach, FL|25.791|-80.130||
Arden-Arcade, CA|38.602|-121.379||
Westminster, CA|33.759|-118.007||
Longmont, CO|40.167|-105.102||
Santa Barbara, CA|34.421|-119.698||
Redding, CA|40.587|-122.392||
Macon, GA|32.841|-83.632||
Meridian, ID|43.612|-116.392||
San Leandro, CA|37.725|-122.156||
Greenville, NC|35.613|-77.366||
Edmond, OK|35.653|-97.478||
Chinatown, NY|40.716|-73.996||
Nampa, ID|43.541|-116.563||
Trenton, NJ|40.217|-74.743||
Sandy Hills, UT|40.581|-111.851||
Newton, MA|42.337|-71.209||
Toms River, NJ|39.954|-74.198||
Carmel, IN|39.978|-86.118||
Norwalk, CT|41.118|-73.408||
Waukegan, IL|42.364|-87.845||
Deltona, FL|28.901|-81.264||
Hawthorne, CA|33.916|-118.353||
Fort Smith, AR|35.386|-94.399||
Suffolk, VA|36.728|-76.585||
Sugar Land, TX|29.620|-95.635||
Livermore, CA|37.682|-121.768||
Nashua, NH|42.765|-71.468||
Reading, PA|40.336|-75.927||
Concord, NC|35.409|-80.582||
Indio, CA|33.721|-116.217||
Rio Rancho, NM|35.233|-106.664||
Enchanted Hills, NM|35.337|-106.593||
Santa Fe, NM|35.687|-105.938||
Sandy, UT|40.592|-111.884||
Whittier, CA|33.979|-118.033||
Canarsie, NY|40.644|-73.901||
Kirkland, WA|47.681|-122.209||
Menifee, CA|33.728|-117.146||
Newport Beach, CA|33.619|-117.929||
Tracy, CA|37.740|-121.426||
Citrus Heights, CA|38.707|-121.281||
Bend, OR|44.058|-121.315||
Canton, MI|42.309|-83.482||
Lehigh Acres, FL|26.625|-81.625||
Greenburgh, NY|41.033|-73.843||
Bloomington, MN|44.841|-93.298||
West Town, IL|41.894|-87.675||
Germantown, MD|39.173|-77.272||
Clifton, NJ|40.858|-74.164||
Duluth, MN|46.783|-92.107||
Champaign, IL|40.116|-88.243||
Near North Side, IL|41.900|-87.635||
Chino, CA|34.012|-117.689||
Alhambra, CA|34.095|-118.127||
Ogden, UT|41.223|-111.974||
Redwood City, CA|37.485|-122.236||
Bellingham, WA|48.760|-122.488||
OFallon, MO|38.811|-90.700||
Hoover, AL|33.405|-86.811||
Melbourne, FL|28.084|-80.608||
Danbury, CT|41.395|-73.454||
East Norwalk, CT|41.106|-73.398||
Edinburg, TX|26.302|-98.163||
Sunrise, FL|26.134|-80.113||
Bloomington, IN|39.165|-86.526||
Cicero, IL|41.846|-87.754||
Hemet, CA|33.748|-116.973||
San Pedro, CA|33.736|-118.292||
Ahwatukee Foothills, AZ|33.342|-111.984|-7|
Johns Creek, GA|34.029|-84.199||
Mission, TX|26.216|-98.325||
Troy, MI|42.606|-83.150||
Buena Park, CA|33.868|-117.998||
Mid-City, CA|34.041|-118.361||
Palm Coast, FL|29.585|-81.208||
Fayetteville, AR|36.063|-94.157||
Sioux City, IA|42.500|-96.400||
Lake Forest, CA|33.647|-117.689||
Merced, CA|37.302|-120.483||
Longview, TX|32.501|-94.740||
Bryan, TX|30.674|-96.370||
Westland, MI|42.324|-83.400||
Warwick, RI|41.700|-71.416||
Lakewood, CA|33.854|-118.134||
Farmington Hills, MI|42.485|-83.377||
San Tan Valley, AZ|33.191|-111.528|-7|
Mount Pleasant, SC|32.794|-79.863||
Cranston, RI|41.780|-71.437||
Largo, FL|27.910|-82.788||
Homestead, FL|25.469|-80.478||
South Suffolk, VA|36.717|-76.590||
Avondale, AZ|33.436|-112.350|-7|
Tustin, CA|33.746|-117.826||
Mountain View, CA|37.386|-122.084||
Napa, CA|38.297|-122.286||
Somerville, MA|42.388|-71.100||
Kendall, FL|25.679|-80.317||
Lawrence, MA|42.707|-71.163||
Parma, OH|41.405|-81.723||
New Rochelle, NY|40.911|-73.782||
Lynchburg, VA|37.414|-79.142||
Medford, OR|42.327|-122.876||
Deerfield Beach, FL|26.318|-80.100||
Sylmar, CA|34.308|-118.449||
Pleasanton, CA|37.662|-121.875||
Belmont Cragin, IL|41.932|-87.769||
Brooklyn Park, MN|45.094|-93.356||
Goodyear, AZ|33.435|-112.358|-7|
Kennewick, WA|46.211|-119.137||
Alameda, CA|37.771|-122.261||
Town n Country, FL|28.011|-82.577||
Bellflower, CA|33.882|-118.117||
Chino Hills, CA|33.994|-117.759||
Bloomington, IL|40.484|-88.994||
Alafaya, FL|28.564|-81.211||
Springdale, AR|36.187|-94.129||
Racine, WI|42.726|-87.783||
Hammond, IN|41.583|-87.500||
Milpitas, CA|37.428|-121.907||
Gary, IN|41.593|-87.346||
Scranton, PA|41.409|-75.665||
Baldwin Park, CA|34.085|-117.961||
Auburn, WA|47.307|-122.228||
Fishers, IN|39.956|-86.014||
Saint Joseph, MO|39.769|-94.847||
Pharr, TX|26.195|-98.184||
Upland, CA|34.098|-117.648||
Folsom, CA|38.678|-121.176||
Baytown, TX|29.735|-94.977||
San Ramon, CA|37.780|-121.978||
Camden, NJ|39.926|-75.120||
Lake Charles, LA|30.213|-93.204||
Kalamazoo, MI|42.292|-85.587||
Brick, NJ|40.059|-74.137||
Arlington Heights, IL|42.088|-87.981||
Plymouth, MN|45.011|-93.456||
South Ozone Park, NY|40.670|-73.819||
Doral, FL|25.820|-80.355||
Waterford, MI|42.693|-83.412||
Evanston, IL|42.041|-87.690||
Manteca, CA|37.797|-121.216||
Wyoming, MI|42.913|-85.705||
Loveland, CO|40.398|-105.075||
Cheektowaga, NY|42.903|-78.755||
Kings Bridge, NY|40.879|-73.905||
Bismarck, ND|46.808|-100.784||
Perris, CA|33.783|-117.229||
Bethlehem, PA|40.626|-75.370||
Albany, GA|31.579|-84.156||
Schaumburg, IL|42.033|-88.083||
Gastonia, NC|35.262|-81.187||
Brownsville, NY|40.661|-73.920||
Union City, CA|37.596|-122.019||
Bolingbrook, IL|41.699|-88.068||
Iowa City, IA|41.661|-91.530||
Layton, UT|41.060|-111.971||
Missouri City, TX|29.619|-95.538||
Appleton, WI|44.262|-88.415||
Shelby, MI|42.671|-83.033||
Fort Myers, FL|26.622|-81.841||
Boynton Beach, FL|26.525|-80.066||
Jonesboro, AR|35.842|-90.704||
South Lawndale, IL|41.844|-87.713||
Logan Square, IL|41.923|-87.699||
Rapid City, SD|44.081|-103.231||
Warner Robins, GA|32.616|-83.627||
Rochester Hills, MI|42.658|-83.150||
Decatur, IL|39.840|-88.955||
Southfield, MI|42.473|-83.222||
Saint George, UT|37.104|-113.584||
New Britain, CT|41.661|-72.780||
Daytona Beach, FL|29.211|-81.023||
Franklin, TN|35.925|-86.869||
Turlock, CA|37.495|-120.847||
Temple, TX|31.098|-97.343||
West Ridge, IL|42.000|-87.693||
Apple Valley, CA|34.501|-117.186||
Lynwood, CA|33.930|-118.211||
Waukesha, WI|43.012|-88.231||
Canton, OH|40.799|-81.378||
Gulfport, MS|30.367|-89.093||
Pawtucket, RI|41.879|-71.383||
Lauderhill, FL|26.140|-80.213||
Rock Hill, SC|34.925|-81.025||
Silver Spring, MD|38.991|-77.026||
West Gulfport, MS|30.404|-89.094||
Flower Mound, TX|33.015|-97.097||
Centreville, VA|38.840|-77.429||
Lafayette, IN|40.417|-86.875||
Passaic, NJ|40.857|-74.128||
Riverview, FL|27.866|-82.326||
Redlands, CA|34.056|-117.183||
Missoula, MT|46.872|-113.994||
Rancho Cordova, CA|38.589|-121.303||
Wilmington, DE|39.746|-75.547||
New Braunfels, TX|29.703|-98.124||
Cherry Hill, NJ|39.935|-75.031||
Flagstaff, AZ|35.198|-111.651|-7|
Muncie, IN|40.193|-85.386||
Mira Mesa, CA|32.916|-117.144||
Woodland Hills, CA|34.168|-118.606||
Weston, FL|26.100|-80.400||
Frederick, MD|39.414|-77.411||
Pasco, WA|46.240|-119.101||
Pittsburg, CA|38.028|-121.885||
Ridgewood, NY|40.700|-73.906||
Palatine, IL|42.110|-88.034||
North Richland Hills, TX|32.834|-97.229||
Union City, NJ|40.780|-74.024||
Kissimmee, FL|28.305|-81.417||
Walnut Creek, CA|37.906|-122.065||
Cordova, TN|35.156|-89.776||
Mount Vernon, NY|40.913|-73.837||
Conroe, TX|30.312|-95.456||
Dothan, AL|31.223|-85.390||
Northridge, CA|34.228|-118.537||
Waterloo, IA|42.493|-92.343||
Maple Grove, MN|45.072|-93.456||
Framingham, MA|42.279|-71.416||
Redondo Beach, CA|33.849|-118.388||
Bossier City, LA|32.516|-93.732||
Yorba Linda, CA|33.889|-117.813||
Woodbury, MN|44.924|-92.959||
Eau Claire, WI|44.811|-91.498||
Waldorf, MD|38.625|-76.939||
Forest Hills, NY|40.716|-73.850||
Davis, CA|38.545|-121.741||
Glen Burnie, MD|39.163|-76.625||
Camarillo, CA|34.216|-119.038||
Victoria, TX|28.805|-97.004||
Gaithersburg, MD|39.143|-77.201||
Jacksonville, NC|34.754|-77.430||
South San Francisco, CA|37.655|-122.408||
Kenner, LA|29.994|-90.242||
Jackson Heights, NY|40.756|-73.885||
Rockville, MD|39.084|-77.153||
Jackson, TN|35.615|-88.814||
Lincoln Park, IL|41.922|-87.648||
Yuba City, CA|39.140|-121.617||
Portland, ME|43.657|-70.259||
Palo Alto, CA|37.442|-122.143||
Casas Adobes, AZ|32.323|-110.995|-7|
Marysville, WA|48.052|-122.177||
South Jordan, UT|40.562|-111.930||
Oshkosh, WI|44.025|-88.543||
North Little Rock, AR|34.770|-92.267||
Bayside, NY|40.768|-73.777||
Bayonne, NJ|40.669|-74.114||
Eagan, MN|44.804|-93.167||
Delray Beach, FL|26.461|-80.073||
Johnson City, TN|36.313|-82.353||
Dale City, VA|38.637|-77.311||
Cedar Park, TX|30.505|-97.820||
Parkchester, NY|40.839|-73.860||
Atascocita, TX|29.999|-95.177||
Saint Cloud, MN|45.561|-94.162||
Ellicott City, MD|39.267|-76.798||
Laguna Niguel, CA|33.523|-117.708||
Saint Charles, MO|38.784|-90.481||
Harlingen, TX|26.191|-97.696||
San Clemente, CA|33.427|-117.612||
West Lynchburg, VA|37.403|-79.178||
Middletown, NJ|40.394|-74.117||
Framingham Center, MA|42.297|-71.437||
Schenectady, NY|42.814|-73.940||
Cheyenne, WY|41.140|-104.820||
Broomfield, CO|39.921|-105.087||
Ames, IA|42.035|-93.620||
Park Slope, NY|40.670|-73.986||
Shawnee, KS|39.042|-94.720||
Reseda, CA|34.201|-118.536||
Conway, AR|35.089|-92.442||
East Orange, NJ|40.767|-74.205||
Portage Park, IL|41.958|-87.765||
Skokie, IL|42.033|-87.733||
West Bloomfield Township, MI|42.569|-83.384||
Tamarac, FL|26.213|-80.250||
Youngstown, OH|41.100|-80.650||
Lodi, CA|38.130|-121.272||
North Hollywood, CA|34.172|-118.379||
Greenville, SC|34.853|-82.394||
Celina, TX|33.325|-96.784||
Mansfield, TX|32.563|-97.142||
Santa Cruz, CA|36.974|-122.031||
Pico Rivera, CA|33.983|-118.097||
Madera, CA|36.961|-120.061||
Janesville, WI|42.683|-89.019||
West Des Moines, IA|41.577|-93.711||
Montebello, CA|34.009|-118.105||
Georgetown, TX|30.633|-97.677||
Alpharetta, GA|34.075|-84.294||
Lorain, OH|41.453|-82.182||
Bowling Green, KY|36.990|-86.444||
Flatlands, NY|40.621|-73.935||
Dundalk, MD|39.251|-76.521||
Eden Prairie, MN|44.855|-93.471||
North Bergen, NJ|40.804|-74.012||
Florence-Graham, CA|33.968|-118.244||
Waltham, MA|42.376|-71.236||
West Hartford, CT|41.762|-72.742||
Rogers, AR|36.332|-94.119||
Carol City, FL|25.941|-80.246||
Encinitas, CA|33.037|-117.292||
East Village, NY|40.729|-73.987||
Haverhill, MA|42.776|-71.077||
Jupiter, FL|26.934|-80.094||
Council Bluffs, IA|41.262|-95.861||
Wellington, FL|26.659|-80.241||
West Coon Rapids, MN|45.160|-93.350||
North Miami, FL|25.890|-80.187||
Hamilton, OH|39.400|-84.561||
North Port, FL|27.044|-82.236||
Tulare, CA|36.208|-119.347||
Coon Rapids, MN|45.120|-93.288||
Millcreek, UT|40.687|-111.875||
La Habra, CA|33.932|-117.946||
Blaine, MN|45.161|-93.235||
Auburn, AL|32.610|-85.481||
Lake Elsinore, CA|33.668|-117.327||
Carmichael, CA|38.617|-121.328||
Taylor, MI|42.241|-83.270||
Burnsville, MN|44.768|-93.278||
Monterey Park, CA|34.063|-118.123||
Castro Valley, CA|37.694|-122.086||
Irvington, NJ|40.732|-74.235||
Rocklin, CA|38.791|-121.236||
Utica, NY|43.101|-75.233||
Malden, MA|42.425|-71.066||
National City, CA|32.678|-117.099||
Financial District, NY|40.708|-74.009||
Springfield, OR|44.046|-123.022||
Bethesda, MD|38.981|-77.100||
Terre Haute, IN|39.467|-87.414||
Vineland, NJ|39.486|-75.026||
West Hollywood, FL|26.021|-80.184||
San Marcos, TX|29.883|-97.941||
Brentwood, NY|40.781|-73.246||
Lakeville, MN|44.650|-93.243||
West Allis, WI|43.017|-88.007||
Redmond, WA|47.674|-122.122||
Canoga Park, CA|34.201|-118.598||
Cupertino, CA|37.323|-122.032||
Taylorsville, UT|40.668|-111.939||
Bristol, CT|41.672|-72.949||
Moore, OK|35.340|-97.487||
Gardena, CA|33.888|-118.309||
Petaluma, CA|38.232|-122.637||
Bensalem, PA|40.105|-74.951||
Grand Junction, CO|39.064|-108.551||
Casper, WY|42.867|-106.313||
Rowlett, TX|32.903|-96.564||
La Mesa, CA|32.768|-117.023||
Pine Hills, FL|28.558|-81.453||
Bensonhurst, NY|40.602|-73.994||
Coney Island, NY|40.578|-73.994||
Rancho Penasquitos, CA|32.959|-117.115||
Valley Glen, CA|34.186|-118.420||
Meriden, CT|41.538|-72.807||
Pontiac, MI|42.639|-83.291||
Port Orange, FL|29.138|-80.996||
Hamden, CT|41.396|-72.897||
Lakewood, WA|47.172|-122.518||
Fountainebleau, FL|25.773|-80.348||
Saint Clair Shores, MI|42.497|-82.889||
Springfield, OH|39.924|-83.809||
Great Falls, MT|47.500|-111.301||
Chapel Hill, NC|35.913|-79.056||
Canyon Country, CA|34.423|-118.472||
Huntington Park, CA|33.982|-118.225||
Lancaster, PA|40.038|-76.306||
Coconut Creek, FL|26.252|-80.179||
Leander, TX|30.579|-97.853||
Idaho Falls, ID|43.467|-112.034||
San Rafael, CA|37.974|-122.531||
Noblesville, IN|40.046|-86.009||
Marietta, GA|33.953|-84.550||
Fairfield, CT|41.141|-73.264||
Owensboro, KY|37.774|-87.113||
Eastvale, CA|33.964|-117.564||
Royal Oak, MI|42.489|-83.145||
Brentwood, CA|37.932|-121.696||
Dubuque, IA|42.501|-90.665||
Brookline, MA|42.332|-71.121||
Novi, MI|42.481|-83.475||
Des Plaines, IL|42.033|-87.883||
Carson City, NV|39.164|-119.767||
Orland Park, IL|41.630|-87.854||
Bartlett, TN|35.205|-89.874||
Woodland, CA|38.679|-121.773||
Lehi, UT|40.392|-111.851||
White Plains, NY|41.034|-73.763||
Arcadia, CA|34.140|-118.035||
Reston, VA|38.969|-77.341||
Ocala, FL|29.187|-82.140||
Clay, NY|43.186|-76.172||
Central City, AZ|33.440|-112.058|-7|
South Vineland, NJ|39.446|-75.029||
Sanford, FL|28.801|-81.273||
Bowie, MD|38.943|-76.730||
Kokomo, IN|40.486|-86.134||
Wayne, NJ|40.925|-74.277||
Santee, CA|32.838|-116.974||
Dublin, CA|37.702|-121.936||
Palm Harbor, FL|28.078|-82.764||
Medford, MA|42.418|-71.106||
Midwest City, OK|35.450|-97.397||
Center City, PA|39.951|-75.159||
Margate, FL|26.245|-80.206||
South Whittier, CA|33.950|-118.039||
Tinley Park, IL|41.573|-87.784||
Pflugerville, TX|30.439|-97.620||
New Brunswick, NJ|40.486|-74.452||
Grand Forks, ND|47.925|-97.033||
Fountain Valley, CA|33.709|-117.954||
North Hills, CA|34.236|-118.485||
Diamond Bar, CA|34.029|-117.810||
Taunton, MA|41.900|-71.090||
Oak Lawn, IL|41.711|-87.758||
Union, NJ|40.698|-74.263||
Ankeny, IA|41.730|-93.606||
Chicopee, MA|42.149|-72.608||
Irving Park, IL|41.953|-87.736||
Berwyn, IL|41.851|-87.794||
Manhattan, KS|39.184|-96.572||
Kendale Lakes, FL|25.708|-80.407||
Smyrna, GA|33.884|-84.514||
Dearborn Heights, MI|42.337|-83.273||
Porterville, CA|36.065|-119.017||
Piscataway, NJ|40.499|-74.399||
Hendersonville, TN|36.305|-86.620||
Morningside Heights, NY|40.810|-73.963||
Rocky Mount, NC|35.938|-77.791||
Corvallis, OR|44.565|-123.262||
Olympia, WA|47.045|-122.902||
Valdosta, GA|30.833|-83.280||
Hanford, CA|36.327|-119.646||
Castle Rock, CO|39.372|-104.856||
Greenwood, IN|39.614|-86.107||
Chicago Lawn, IL|41.775|-87.696||
Hempstead, NY|40.706|-73.619||
Novato, CA|38.107|-122.570||
Kettering, OH|39.690|-84.169||
Bellevue, NE|41.137|-95.891||
Shoreline, WA|47.756|-122.342||
Decatur, AL|34.606|-86.983||
Paramount, CA|33.889|-118.160||
Port Arthur, TX|29.885|-93.942||
Abington, PA|40.121|-75.118||
Anderson, IN|40.105|-85.680||
Tamiami, FL|25.759|-80.398||
Towson, MD|39.401|-76.602||
North Chicopee, MA|42.183|-72.600||
Uptown, IL|41.966|-87.653||
Sarasota, FL|27.336|-82.531||
Cypress Hills, NY|40.677|-73.891||
West Haven, CT|41.271|-72.947||
Rosemead, CA|34.081|-118.073||
Edgewater, IL|41.983|-87.664||
Jackson, NJ|39.776|-74.862||
Highland, CA|34.128|-117.209||
Mount Prospect, IL|42.066|-87.937||
Colton, CA|34.074|-117.314||
Encanto, AZ|33.479|-112.078|-7|
Pocatello, ID|42.871|-112.446||
Bradenton, FL|27.499|-82.575||
Rogers Park, IL|42.009|-87.667||
Weymouth, MA|42.221|-70.940||
Port Charlotte, FL|26.976|-82.091||
Normal, IL|40.514|-88.991||
Spring, TX|30.080|-95.417||
Allapattah, FL|25.815|-80.224||
Richland, WA|46.286|-119.284||
Euless, TX|32.837|-97.082||
Blue Springs, MO|39.017|-94.282||
East Pensacola Heights, FL|30.429|-87.180||
Hacienda Heights, CA|33.993|-117.969||
Ozone Park, NY|40.677|-73.844||
Briarwood, NY|40.709|-73.815||
Cathedral City, CA|33.780|-116.465||
Lakewood, NJ|40.098|-74.218||
Elyria, OH|41.368|-82.108||
Pensacola, FL|30.421|-87.217||
Wheaton, IL|41.866|-88.107||
Commerce City, CO|39.808|-104.934||
Hoboken, NJ|40.744|-74.032||
Watsonville, CA|36.910|-121.757||
Lake Havasu City, AZ|34.484|-114.322|-7|
Little Havana, FL|25.768|-80.233||
Revere, MA|42.408|-71.012||
West New York, NJ|40.788|-74.014||
Yucaipa, CA|34.034|-117.043||
Gilroy, CA|37.006|-121.568||
Poinciana, FL|28.140|-81.458||
University of Texas, TX|30.286|-97.739||
Kingsport, TN|36.548|-82.562||
Levittown, PA|40.155|-74.829||
Palm Beach Gardens, FL|26.823|-80.139||
Milford, CT|41.222|-73.056||
Delano, CA|35.769|-119.247||
West Sacramento, CA|38.580|-121.530||
Huntersville, NC|35.411|-80.843||
Perth Amboy, NJ|40.507|-74.265||
Sherman Oaks, CA|34.151|-118.449||
Southaven, MS|34.989|-90.013||
Saint Peters, MO|38.800|-90.627||
Downtown DC, DC|38.894|-77.020||
Harrisonburg, VA|38.450|-78.869||
Peabody, MA|42.528|-70.929||
Placentia, CA|33.872|-117.870||
Lenexa, KS|38.954|-94.734||
DeSoto, TX|32.590|-96.857||
Burlington, NC|36.096|-79.438||
South Hill, WA|47.141|-122.270||
Elkhart, IN|41.682|-85.977||
La Crosse, WI|43.801|-91.240||
Oak Park, IL|41.885|-87.784||
Florissant, MO|38.789|-90.323||
Sammamish, WA|47.642|-122.080||
Wakefield, NY|40.898|-73.852||
Albany, OR|44.637|-123.106||
Hoffman Estates, IL|42.043|-88.080||
Albany Park, IL|41.968|-87.723||
Methuen, MA|42.726|-71.191||
Glendora, CA|34.136|-117.865||
Wilmington, CA|33.780|-118.263||
Queens Village, NY|40.727|-73.742||
Brookhaven, GA|33.858|-84.340||
Levittown, NY|40.726|-73.514||
Palm Desert, CA|33.723|-116.377||
Joplin, MO|37.084|-94.513||
Enid, OK|36.396|-97.878||
Bonita Springs, FL|26.340|-81.779||
Irondequoit, NY|43.213|-77.580||
Caldwell, ID|43.663|-116.687||
Minnetonka, MN|44.913|-93.503||
Pinellas Park, FL|27.843|-82.700||
Battle Creek, MI|42.317|-85.178||
Casa Grande, AZ|32.880|-111.757|-7|
South Shore, IL|41.762|-87.578||
Mott Haven, NY|40.809|-73.923||
The Villages, FL|28.934|-81.960||
Grand Island, NE|40.925|-98.342||
Grapevine, TX|32.934|-97.078||
Stratford, CT|41.185|-73.133||
Kentwood, MI|42.869|-85.645||
City of Milford (balance), CT|41.224|-73.062||
Tigard, OR|45.431|-122.771||
East Hartford, CT|41.782|-72.612||
Apple Valley, MN|44.732|-93.218||
Plainfield, NJ|40.634|-74.407||
Leesburg, VA|39.116|-77.564||
Parsippany, NJ|40.858|-74.426||
Coral Gables, FL|25.721|-80.268||
The Trails of Frisco, TX|33.161|-96.872||
The Hammocks, FL|25.671|-80.445||
Buckeye, AZ|33.370|-112.584|-7|
Flagami, FL|25.762|-80.316||
Catalina Foothills, AZ|32.298|-110.919|-7|
Lakewood, OH|41.482|-81.798||
North La Crosse, WI|43.846|-91.248||
Burien, WA|47.470|-122.347||
Havertown, PA|39.981|-75.309||
Logan, UT|41.735|-111.834||
South Peabody, MA|42.510|-70.949||
Aliso Viejo, CA|33.565|-117.727||
Harrisburg, PA|40.274|-76.884||
Galveston, TX|29.301|-94.798||
Poway, CA|32.963|-117.036||
Edina, MN|44.890|-93.350||
Minnetonka Mills, MN|44.941|-93.442||
Stonecrest, GA|33.708|-84.135||
''',
  'CA': '''
Toronto|43.706|-79.399||
Montréal|45.509|-73.588||Montreal
Calgary|51.050|-114.085|-6|
Ottawa|45.411|-75.698||
Edmonton|53.550|-113.469|-6|
Winnipeg|49.884|-97.147|-5|
Mississauga|43.579|-79.658||
Vancouver|49.250|-123.119|-7|
Brampton|43.683|-79.766||
Hamilton|43.250|-79.850||
Surrey|49.106|-122.825|-7|
Québec|46.812|-71.215||Quebec
Halifax|44.643|-63.577||
Laval|45.570|-73.692||
London|42.983|-81.233||
Etobicoke|43.644|-79.570||
Markham|43.867|-79.266||
Vaughan|43.836|-79.498||
Gatineau|45.477|-75.702||
Victoria|48.436|-123.352|-7|
Saskatoon|52.132|-106.669|-6|
Kitchener|43.425|-80.511||
Burnaby|49.266|-122.953|-7|
Windsor|42.300|-83.017||
Longueuil|45.515|-73.468||
Regina|50.450|-104.618|-6|
Oakville|43.450|-79.683||
Richmond|49.170|-123.137|-7|
Richmond Hill|43.871|-79.437||
Burlington|43.386|-79.837||
Nepean|45.336|-75.722||
Oshawa|43.900|-78.850||
Greater Sudbury|46.490|-80.990||
Newton|49.133|-122.850|-7|
Gloucester|45.350|-75.633||
Saguenay|48.417|-71.066||
Coquitlam|49.285|-122.782|-7|
Barrie|44.400|-79.666||
Rosemont–La Petite-Patrie|45.537|-73.607||
Villeray–Saint-Michel–Parc-Extension|45.559|-73.605||
Kelowna|49.883|-119.486|-7|
Trois-Rivières|46.345|-72.548||Trois-Rivieres
Guelph|43.546|-80.256||
Lévis|46.803|-71.178||Levis
Mercier–Hochelaga-Maisonneuve|45.572|-73.546||
Abbotsford|49.058|-122.253|-7|
Whitby|43.883|-78.933||
St. Catharines|43.171|-79.243||
Ahuntsic-Cartierville|45.567|-73.667||
Le Vieux-Longueuil|45.537|-73.508||
Milton|43.517|-79.883||
Langley|49.101|-122.659|-7|
Kingston|44.230|-76.481||
Cambridge|43.360|-80.313||
Sherbrooke|45.400|-71.899||
Orléans|45.457|-75.504||Orleans
Ottawa South|45.392|-75.687||
Saint-Louis-de-Terrebonne|45.702|-73.787||
Ajax|43.850|-79.033||
Saanich|48.550|-123.369|-7|
Rivière-des-Prairies–Pointe-aux-Trembles|45.641|-73.585||Riviere-des-Prairies–Pointe-aux-Trembles
Terrebonne|45.700|-73.647||
Sainte-Foy|46.781|-71.292||
St. John's|47.565|-52.709||St. Johns
Thunder Bay|48.382|-89.250||
La Cité-Limoilou|46.829|-71.226||La Cite-Limoilou
Sydney|46.135|-60.183||
Le Plateau-Mont-Royal|45.528|-73.581||
Waterloo|43.467|-80.516||
Ville-Marie|45.499|-73.570||
Brantford|43.133|-80.266||
Kamloops|50.666|-120.319|-7|
Lethbridge|49.700|-112.819|-6|
Whalley|49.179|-122.867|-7|
Delta|49.089|-123.053|-7|
Chilliwack|49.166|-121.953|-7|
Dartmouth|44.671|-63.577||
Red Deer|52.267|-113.802|-6|
Niagara Falls|43.100|-79.066||
Saint-Laurent|45.500|-73.666||
Saint-Jean-sur-Richelieu|45.307|-73.263||
Chomedey|45.533|-73.750||
Pickering|43.900|-79.133||
Newmarket|44.050|-79.466||
Nanaimo|49.166|-123.940|-7|
Airdrie|51.300|-114.035|-6|
Kanata|45.300|-75.916||
La Haute-Saint-Charles|46.890|-71.372||
North Vancouver|49.316|-123.069|-7|
Montréal-Nord|45.602|-73.631||Montreal-Nord
Le Sud-Ouest|45.472|-73.590||
Moncton|46.095|-64.796||
Peterborough|44.300|-78.316||
Repentigny|45.742|-73.450||
Charlesbourg|46.899|-71.305||
Saint-Hubert|45.500|-73.416||
Maple Ridge|49.219|-122.602|-7|
Beauport|46.859|-71.192||
East Hastings|49.272|-123.062|-7|
Saint-Léonard|45.588|-73.595||Saint-Leonard
Willowdale|43.767|-79.399||
Prince George|53.917|-122.753|-7|
New Westminster|49.207|-122.911|-7|
South Surrey|49.050|-122.792|-7|
Les Rivières|46.818|-71.272||Les Rivieres
Caledon|43.865|-79.993||
Stoney Creek|43.217|-79.766||
Cloverdale|49.108|-122.728|-7|
Pierrefonds-Roxboro|45.502|-73.842||
Nutana Sector|52.100|-106.637|-6|
Sarnia|42.979|-82.404||
Sault Ste. Marie|46.517|-84.333||
Saint John|45.271|-66.056||
Sherwood Park|53.517|-113.319|-6|
Grande Prairie|55.167|-118.803|-6|
Confederation|52.139|-106.704|-6|
Brossard|45.450|-73.466||
Verdun|45.460|-73.571||
Chicoutimi|48.420|-71.064||
Notre-Dame-de-Grâce|45.477|-73.614||Notre-Dame-de-Grace
Fort McMurray|56.727|-111.381|-6|
Granby|45.400|-72.732||
Waterfront Communities-The Island|43.634|-79.377||
Fleetwood|49.167|-122.800|-7|
Fort Garry South|49.792|-97.164|-5|
Guildford|49.192|-122.800|-7|
Hull|45.428|-75.711||
Medicine Hat|50.039|-110.677|-6|
Fredericton|45.945|-66.666||
Halton Hills|43.640|-79.931||
Brighouse-City Centre|49.167|-123.133|-7|
Downtown Vancouver|49.283|-123.119|-7|
Norfolk County|42.833|-80.383||
North Delta|49.167|-122.917|-7|
Drummondville|45.883|-72.482||
Pierrefonds|45.460|-73.893||
Port Coquitlam|49.266|-122.769|-7|
St. Albert|53.633|-113.635|-6|
Aylmer|45.400|-75.806||
Saint-Michel|45.568|-73.622||
Aurora|44.000|-79.466||
Saint-Jérôme|45.780|-74.004||Saint-Jerome
Jonquière|48.416|-71.249||Jonquiere
Woburn|43.767|-79.228||
Metrotown|49.225|-123.000|-7|
Welland|42.983|-79.250||
University Heights|52.144|-106.579|-6|
Lower Sackville|44.776|-63.679||
Renfrew-Collingwood|49.245|-123.038|-7|
Lakewood|52.108|-106.590|-6|
Belleville|44.167|-77.383||
Willowdale East|43.771|-79.401||
North Bay|46.317|-79.466||
Saint-Hyacinthe|45.631|-72.957||
''',
  'AU': '''
Sydney|-33.868|151.207||
Melbourne|-37.814|144.963||
Brisbane|-27.468|153.028|10|
Perth|-31.952|115.861|8|
Adelaide|-34.929|138.599||
Gold Coast|-28.000|153.431|10|
Newcastle|-32.930|151.780||
Sunshine Coast|-26.657|153.080|10|
Canberra|-35.283|149.128||
Central Coast|-33.430|151.371||
Logan City|-27.639|153.109|10|
Geelong|-38.147|144.361||
Wollongong|-34.424|150.893||
Hobart|-42.879|147.329||
Townsville|-19.266|146.806|10|
Cairns|-16.924|145.766|10|
Toowoomba|-27.561|151.954|10|
Darwin|-12.461|130.842|9.5|
City of Port Phillip|-37.834|144.938||
Ballarat|-37.566|143.850||
Mandurah|-32.527|115.722|8|
Bendigo|-36.758|144.280||
Caloundra|-26.803|153.122|10|
Launceston|-41.439|147.135||
Maitland|-32.733|151.557||
Tuggeranong|-35.416|149.070||
Mackay|-21.153|149.166|10|
Rockhampton|-23.380|150.506|10|
Coffs Harbour|-30.296|153.114||
Blue Mountains|-33.713|150.331||
Bunbury|-33.327|115.641|8|
Bundaberg|-24.866|152.348|10|
Adelaide Hills|-34.911|138.707||
Point Cook|-37.915|144.751||
Craigieburn|-37.600|144.950||
Pittwater|-33.666|151.302||
Melbourne City Centre|-37.815|144.967||
Tarneit|-37.836|144.660||
Pakenham|-38.070|145.474||
Hervey Bay|-25.288|152.769|10|
Port Macquarie|-31.431|152.909||
Reservoir|-37.717|145.000||
Berwick|-38.033|145.350||
Werribee|-37.900|144.667||
''',
  'DE': '''
Berlin|52.524|13.411||
Hamburg|53.551|9.993||
Munich|48.137|11.575||
Köln|50.933|6.950||Koln
Frankfurt am Main|50.116|8.684||
Düsseldorf|51.223|6.779||Dusseldorf
Stuttgart|48.782|9.177||
Essen|51.457|7.012||
Dortmund|51.515|7.466||
Dresden|51.051|13.738||
Bremen|53.076|8.807||
Nuremberg|49.454|11.078||
Hannover|52.371|9.733||
Leipzig|51.340|12.371||
Duisburg|51.432|6.765||
Wandsbek|53.583|10.083||
Bochum|51.482|7.216||
Wuppertal|51.256|7.148||
Bielefeld|52.033|8.533||
Bonn|50.734|7.095||
Hamburg-Nord|53.589|9.984||
Münster|51.962|7.626||Munster
Mannheim|49.489|8.467||
Hamburg-Mitte|53.550|10.017||
Augsburg|48.372|10.899||
Wiesbaden|50.086|8.244||
Marienthal|53.567|10.083||
Karlsruhe|49.009|8.404||
Gelsenkirchen|51.505|7.097||
Eimsbüttel|53.574|9.957||Eimsbuttel
Aachen|50.777|6.083||
Mönchengladbach|51.185|6.442||Monchengladbach
Kiel|54.321|10.135||
Altona|53.550|9.933||
Chemnitz|50.836|12.929||
Braunschweig|52.266|10.527||
Magdeburg|52.131|11.632||
Krefeld|51.336|6.554||
Halle (Saale)|51.482|11.979||
Freiburg|47.996|7.852||
Neue Neustadt|52.150|11.633||
Mainz|49.982|8.280||
Oberhausen|51.478|6.862||
Erfurt|50.977|11.035||
Lübeck|53.869|10.687||Lubeck
Hagen|51.361|7.472||
Rostock|54.089|12.140||
Kassel|51.317|9.500||
Potsdam|52.399|13.066||
Saarbrücken|49.233|7.010||Saarbrucken
Hamm|51.680|7.821||
Mülheim|51.432|6.880||Mulheim
Herne|51.539|7.226||
Harburg|53.461|9.984||
Darmstadt|49.872|8.650||
Osnabrück|52.273|8.050||Osnabruck
Neukölln|52.477|13.431||Neukolln
Solingen|51.173|7.085||
Ludwigshafen am Rhein|49.481|8.446||
Leverkusen|51.030|6.984||
Oldenburg|53.140|8.215||
Kreuzberg|52.500|13.403||
Neuss|51.198|6.685||
Regensburg|49.015|12.102||
Prenzlauer Berg|52.539|13.424||
Heidelberg|49.408|8.691||
Paderborn|51.719|8.754||
Würzburg|49.794|9.951||Wurzburg
Fürth|49.476|10.989||Furth
Charlottenburg|52.517|13.283||
Wolfsburg|52.425|10.781||
Schöneberg|52.498|13.344||Schoneberg
Recklinghausen|51.614|7.197||
Göttingen|51.534|9.932||Gottingen
Heilbronn|49.140|9.221||
Ingolstadt|48.765|11.424||
Ulm|48.398|9.992||
Bottrop|51.524|6.928||
Bergedorf|53.485|10.229||
Pforzheim|48.884|8.699||
Offenbach|50.101|8.766||
Bremerhaven|53.554|8.576||
Friedrichshain|52.516|13.455||
Remscheid|51.180|7.192||
Nippes|50.965|6.953||
Porz am Rhein|50.886|7.058||
Reutlingen|48.491|9.204||
Marzahn|52.545|13.570||
Rodenkirchen|50.893|6.995||
Koblenz|50.354|7.579||
Siegen|50.875|8.024||
Bergisch Gladbach|50.986|7.133||
Salzgitter|52.157|10.415||
Jena|50.929|11.590||
Gera|50.880|12.082||
Moers|51.453|6.633||
Hildesheim|52.151|9.951||
Erlangen|49.591|11.008||
Mitte|52.520|13.405||
Wilmersdorf|52.483|13.317||
Trier|49.756|6.639||
Zwickau|50.727|12.488||
Kaiserslautern|49.443|7.772||
Schwerin|53.629|11.413||
Gütersloh|51.907|8.379||Gutersloh
Gesundbrunnen|52.550|13.391||
Düren|50.804|6.493||Duren
Rahlstedt|53.602|10.157||
Esslingen|48.740|9.305||
Tübingen|48.523|9.052||Tubingen
Iserlohn|51.375|7.703||
Witten|51.444|7.353||
Ratingen|51.297|6.849||
Marl|51.657|7.090||
Lünen|51.616|7.529||Lunen
Gießen|50.587|8.676||Giessen
Hanau am Main|50.134|8.914||
Velbert|51.335|7.043||
Ludwigsburg|48.897|9.192||
Lichterfelde|52.433|13.308||
Flensburg|54.788|9.437||
Wedding|52.547|13.356||
Cottbus|51.758|14.329||
Wilhelmshaven|53.548|8.104||
Hellersdorf|52.533|13.609||
Reinickendorf|52.564|13.336||
Minden|52.290|8.915||
Norderstedt|53.702|9.993||
Villingen-Schwenningen|48.062|8.494||
Konstanz|47.660|9.176||
Worms|49.633|8.359||
Moabit|52.526|13.339||
Neumünster|54.074|9.985||Neumunster
Dorsten|51.662|6.965||
Lüdenscheid|51.220|7.627||Ludenscheid
Marburg an der Lahn|50.809|8.771||
Rheinhausen|51.401|6.712||
Castrop-Rauxel|51.557|7.312||
Bogenhausen|48.152|11.616||
Rheine|52.285|7.441||
Viersen|51.254|6.394||
Delmenhorst|53.051|8.631||
Gladbeck|51.571|6.986||
Arnsberg|51.383|8.083||
Troisdorf|50.809|7.150||
Wattenscheid|51.481|7.143||
Bocholt|51.839|6.615||
Detmold|51.939|8.873||
Bayreuth|49.948|11.579||
Steglitz|52.456|13.332||
Landshut|48.530|12.162||
Lüneburg|53.251|10.415||Luneburg
Billstedt|53.550|10.133||
Celle|52.623|10.080||
Bamberg|49.899|10.901||
Aschaffenburg|49.977|9.152||
Neubrandenburg|53.557|13.261||
Dessau|51.839|12.246||
Lippstadt|51.674|8.345||
Köpenick|52.446|13.575||Kopenick
Aalen|48.838|10.093||
Dinslaken|51.562|6.743||
Neuwied|50.434|7.471||
Unna|51.538|7.690||
Plauen|50.497|12.138||
Pankow|52.569|13.402||
Herten|51.596|7.144||
Herford|52.115|8.673||
Grevenbroich|51.091|6.583||
Weimar|50.980|11.329||
Kerpen|50.870|6.697||
Fulda|50.552|9.675||
Dormagen|51.097|6.832||
Bergheim|50.956|6.640||
Garbsen|52.414|9.590||
Tempelhof|52.467|13.400||
Wesel|51.667|6.620||
Kempten (Allgäu)|47.727|10.314||Kempten (Allgau)
Sindelfingen|48.700|9.017||
Schwäbisch Gmünd|48.799|9.798||Schwabisch Gmund
Rosenheim|47.856|12.122||
Brandenburg an der Havel|52.417|12.550||
Rüsselsheim am Main|49.990|8.423||Russelsheim am Main
Berlin Köpenick|52.443|13.582||Berlin Kopenick
Offenburg|48.474|7.945||
Langenfeld|51.108|6.948||
Stralsund|54.309|13.082||
Hameln|52.104|9.356||
Friedrichshafen|47.657|9.476||
Göppingen|48.704|9.652||Goppingen
Görlitz|51.155|14.989||Gorlitz
Stolberg|50.774|6.226||
Frankfurt (Oder)|52.347|14.551||
Neu-Hohenschönhausen|52.567|13.513||Neu-Hohenschonhausen
Baden-Baden|48.761|8.240||
Hattingen|51.399|7.186||
Hilden|51.168|6.931||
Winterhude|53.594|10.011||
Sankt Augustin|50.775|7.197||
Eschweiler|50.819|6.272||
Friedrichsfelde|52.506|13.508||
Ahlen|51.763|7.889||
Bad Salzuflen|52.086|8.744||
Euskirchen|50.661|6.787||
Meerbusch|51.253|6.688||
Wolfenbüttel|52.164|10.541||Wolfenbuttel
Hürth|50.871|6.868||Hurth
Zehlendorf|52.433|13.250||
Schweinfurt|50.049|10.222||
Neustadt an der Weinstraße|49.350|8.139||Neustadt an der Weinstrasse
Pulheim|51.000|6.806||
Gummersbach|51.026|7.565||
Wilhelmsburg|53.493|10.014||
Waiblingen|48.832|9.316||
Nordhorn|52.431|7.068||
Mariendorf|52.438|13.381||
Universitäts- und Hansestadt Greifswald|54.089|13.402||Universitats- und Hansestadt Greifswald
Cuxhaven|53.868|8.699||
Wetzlar|50.561|8.505||
Menden|51.443|7.778||
Bergkamen|51.616|7.645||
Frechen|50.915|6.812||
Lichtenrade|52.398|13.406||
Bad Homburg vor der Höhe|50.227|8.618||Bad Homburg vor der Hohe
Willich|51.264|6.547||
Emden|53.366|7.208||
Neu-Ulm|48.393|10.011||
Lingen|52.523|7.326||
Erftstadt|50.815|6.794||
Neubrück|51.134|6.639||Neubruck
Lahr|48.340|7.869||
Ibbenbueren|52.280|7.715||
Passau|48.566|13.431||
Gronau|52.211|7.022||
Langenhagen|52.448|9.737||
Schwerte|51.444|7.567||
Speyer|49.321|8.431||
Alt-Hohenschönhausen|52.546|13.501||Alt-Hohenschonhausen
Heidenheim an der Brenz|48.678|10.152||
Treptow|52.494|13.445||
''',
  'FR': '''
Paris|48.853|2.349||
Marseille|43.297|5.381||
Lyon|45.749|4.848||
Toulouse|43.604|1.444||
Nice|43.703|7.266||
Nantes|47.217|-1.553||
Marne La Vallée|48.836|2.642||Marne La Vallee
Strasbourg|48.584|7.746||
Bordeaux|44.841|-0.580||
Montpellier|43.611|3.876||
Lille|50.634|3.055||
Paris 15 Vaugirard|48.841|2.300||
Rennes|48.111|-1.674||
Reims|49.265|4.029||
Le Havre|49.493|0.108||
Paris 20 Ménilmontant|48.865|2.398||Paris 20 Menilmontant
Cergy-Pontoise|49.039|2.078||
Paris 18 Buttes-Montmartre|48.892|2.344||
Paris 13 Gobelins|48.832|2.356||
Paris 19 Buttes-Chaumont|48.882|2.382||
Paris 13e Arrondissement|48.826|2.360||
Saint-Étienne|45.434|4.390||Saint-Etienne
Toulon|43.124|5.928||
Angers|47.472|-0.552||
Dijon|47.313|5.014||
Paris 16 Passy|48.864|2.277||
Paris 17 Batignolles-Monceau|48.883|2.322||
Grenoble|45.179|5.715||
Nîmes|43.837|4.358||Nimes
Clermont-Ferrand|45.780|3.087||
Aix-en-Provence|43.528|5.450||
Saint-Quentin-en-Yvelines|48.772|2.019||
Brest|48.390|-4.486||
Le Mans|48.002|0.203||
Paris 11e Arrondissement|48.858|2.380||
Amiens|49.900|2.300||
Tours|47.395|0.704||
Limoges|45.834|1.248||
Paris 12e Arrondissement|48.835|2.435||
Paris 11 Popincourt|48.857|2.380||
Paris 12 Reuilly|48.841|2.388||
Paris 14 Observatoire|48.833|2.326||
Villeurbanne|45.766|4.880||
Besançon|47.249|6.018||Besancon
Metz|49.119|6.173||
Orléans|47.902|1.904||Orleans
Rouen|49.443|1.099||
Mulhouse|47.752|7.329||
Montreuil|48.864|2.443||
Perpignan|42.698|2.895||
Caen|49.186|-0.359||
Boulogne-Billancourt|48.835|2.241||
Nancy|48.684|6.185||
Lyon 03|45.761|4.852||
Argenteuil|48.948|2.247||
Roubaix|50.694|3.175||
Tourcoing|50.724|3.161||
Saint-Denis|48.936|2.354||
Avignon|43.948|4.809||
Marseille 13|43.319|5.408||
Asnières-sur-Seine|48.917|2.283||Asnieres-sur-Seine
Nanterre|48.892|2.207||
Dunkirk|51.034|2.377||
Lyon 08|45.736|4.869||
Poitiers|46.583|0.343||
Versailles|48.804|2.134||
Courbevoie|48.897|2.257||
Créteil|48.793|2.466||Creteil
Paris 10 Entrepôt|48.871|2.356||Paris 10 Entrepot
Paris 10e Arrondissement|48.877|2.359||
Pau|43.311|-0.356||
Lyon 07|45.745|4.842||
Colombes|48.919|2.254||
Vitry-sur-Seine|48.787|2.403||
Aulnay-sous-Bois|48.938|2.494||
Marseille 08|43.271|5.382||
Marseille 15|43.372|5.354||
Marseille 09|43.254|5.406||
La Rochelle|46.163|-1.152||
Champigny-sur-Marne|48.816|2.494||
Rueil-Malmaison|48.877|2.190||
Antibes|43.581|7.125||
Gare|48.833|2.375||
Saint-Maur-des-Fossés|48.794|2.493||Saint-Maur-des-Fosses
Cannes|43.551|7.013||
Calais|50.952|1.856||
Béziers|43.341|3.214||Beziers
Aubervilliers|48.917|2.383||
Mérignac|44.842|-0.645||Merignac
Bourges|47.083|2.400||
Saint-Nazaire|47.275|-2.218||
Colmar|48.081|7.356||
Maison Blanche|48.826|2.351||
Valence|44.926|4.910||
Quimper|47.996|-4.098||
Drancy|48.926|2.445||
Noisy-le-Grand|48.850|2.563||
Villeneuve-d'Ascq|50.617|3.167||Villeneuve-dAscq
La Seyne-sur-Mer|43.103|5.878||
Levallois-Perret|48.894|2.289||
Marseille 14|43.344|5.380||
Picpus|48.843|2.400||
Chambéry|45.566|5.921||Chambery
Issy-les-Moulineaux|48.821|2.277||
Neuilly-sur-Seine|48.885|2.270||
Troyes|48.301|4.085||
Juan-les-Pins|43.569|7.113||
Antony|48.753|2.297||
La Roche-sur-Yon|46.670|-1.428||
Marseille 12|43.296|5.436||
Lorient|47.748|-3.372||
Sarcelles|48.997|2.378||
Pessac|44.806|-0.632||
Ivry-sur-Seine|48.816|2.385||
Évreux|49.024|1.151||Evreux
Vénissieux|45.697|4.886||Venissieux
Cergy|49.036|2.076||
Clichy|48.900|2.310||
Paris 09 Opéra|48.872|2.340||Paris 09 Opera
Marseille 11|43.291|5.438||
Saint-Quentin|49.849|3.288||
Paris 05 Panthéon|48.845|2.347||Paris 05 Pantheon
Niort|46.323|-0.459||
Belfort|47.642|6.854||
Ajaccio|41.919|8.738||
Vannes|47.657|-2.762||
Sartrouville|48.948|2.192||
Maisons-Alfort|48.812|2.439||
Meaux|48.960|2.879||
Blois|47.594|1.329||
Brive-la-Gaillarde|45.159|1.533||
Arles|43.677|4.630||
Beauvais|49.433|2.083||
Châteauroux|46.812|1.694||Chateauroux
Cholet|47.059|-0.880||
Fréjus|43.433|6.736||Frejus
Pantin|48.894|2.409||
Lyon 06|45.768|4.851||
Saint-Brieuc|48.515|-2.768||
Montauban|44.018|1.354||
Charleville-Mézières|49.769|4.725||Charleville-Mezieres
Albi|43.930|2.148||
Tarbes|43.234|0.071||
Fontenay-sous-Bois|48.854|2.483||
Lyon 09|45.773|4.803||
Évry|48.633|2.440||Evry
Clamart|48.803|2.267||
Marseille 10|43.279|5.415||
Châlons-en-Champagne|48.954|4.367||Chalons-en-Champagne
Narbonne|43.184|3.001||
Saint-Malo|48.647|-2.009||
Laval|48.072|-0.770||
Hyères|43.120|6.129||Hyeres
''',
};
