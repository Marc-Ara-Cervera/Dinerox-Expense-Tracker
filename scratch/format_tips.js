const fs = require('fs');
const path = require('path');

const tipsPath = path.join(__dirname, '..', 'assets', 'education', 'tips.json');
let tips = JSON.parse(fs.readFileSync(tipsPath, 'utf8'));

// Mapa de reemplazos específicos y acortamientos para tips detectados como problemáticos o largos
const overrides = {
  // P1
  "tip_001": "¿Te has pagado ya a ti mismo? Los expertos recomiendan apartar entre el 10% y el 20% de tu sueldo nada más cobrar.",
  "tip_003": "Programa una transferencia automática el día 1: el ahorro debe salir nada más cobrar para evitar la tentación de gastar.",
  "tip_004": "No ahorres lo que te queda tras gastar: gasta lo que te queda tras separar tu porcentaje de ahorro automático.",
  "tip_012": "Haz tu ahorro invisible: mueve el dinero a otra cuenta nada más cobrar para protegerlo de tus impulsos del día a día.",
  "tip_015": "Págate primero incluso si tienes deudas: crea un fondo de emergencia mínimo para no endeudarte más ante un imprevisto.",
  "tip_024": "Aplica la Ley de Parkinson: si apartas el dinero rápido, tu cerebro se adaptará sin esfuerzo a vivir con el resto disponible.",

  // P2
  "tip_051": "Antes de inversiones agresivas, asegura una base sólida con un fondo de emergencia de 3 a 6 meses de tus gastos fijos.",
  "tip_052": "Al empezar, prioriza el control: antes de invertir, construye un colchón de seguridad para no descapitalizarte ante crisis.",
  "tip_053": "El fondo de emergencia te da la tranquilidad para no tomar decisiones desesperadas ni vender activos con pérdidas si la bolsa cae.",
  "tip_054": "Automatiza tu seguridad: programa una transferencia al cobrar para que tu fondo crezca sin depender de tu fuerza de voluntad.",
  "tip_055": "Identifica tus gastos esenciales y multiplícalos por 6: esa es la cifra objetivo para tu fondo de libertad ante imprevistos.",
  "tip_056": "Mantén tu fondo en cuentas remuneradas que ofrezcan liquidez inmediata y seguridad. Prioriza disponibilidad sobre rentabilidad.",
  "tip_057": "Si eres autónomo o tus ingresos varían, construye un fondo de emergencia más amplio, de 6 a 12 meses de gastos básicos.",
  "tip_058": "El fondo de emergencia es intocable: úsalo solo para imprevistos reales (salud, averías) y nunca para caprichos u ofertas.",
  "tip_059": "Tener este colchón te otorga el poder de decir \"no\" a trabajos abusivos, al no depender de la próxima nómina para vivir.",
  "tip_060": "Evita la trampa de la deuda: un fondo de reserva impide que uses tarjetas de crédito o préstamos caros ante un imprevisto.",
  "tip_062": "Revisa tu fondo una vez al año. Si la inflación o tus gastos han subido, tu reserva de emergencia debe crecer a la par.",
  "tip_063": "No dependas del Estado ni de un sueldo fijo; construye tu red de seguridad para no atarte a un empleo que no te gusta.",
  "tip_064": "Separa las cuentas: ten tu fondo de emergencia en un banco distinto al habitual para evitar tentaciones o gastos por impulso.",
  "tip_065": "Elimina gastos hormiga o suscripciones sin usar para crear rápidamente tus primeros 1.000 € o 2.000 € de fondo de reserva.",
  "tip_066": "El fondo de emergencia es la base: sin él, invertir en activos volátiles es una apuesta arriesgada que puede desestabilizarte.",
  "tip_067": "La libertad financiera es saber cuántos meses podrías vivir con tu nivel actual si dejaras de trabajar hoy mismo.",
  "tip_068": "Antes de comprar un coche o una casa, asegúrate de conservar un margen intocable de ahorro reservado para imprevistos.",
  "tip_070": "Ahorrar para imprevistos te enseña a gestionar más capital. Si no cuidas 1.000 €, no sabrás proteger 100.000 €.",
  "tip_071": "En momentos de crisis, la liquidez es el activo más valioso: te protege del pánico y te permite aprovechar oportunidades.",
  "tip_072": "Considera tu fondo como un seguro financiero personal que reduce el estrés al eliminar el miedo al futuro.",
  "tip_073": "No bloquees tu colchón en depósitos con penalizaciones; busca cuentas remuneradas de fácil acceso y garantizadas.",
  "tip_074": "Aunque sea con 20 € o 50 € al mes, empieza hoy tu fondo. La constancia es mucho más importante que la cifra de inicio.",
  "tip_075": "Diferencia el \"ahorro para metas\" (viajes, regalos) de tu \"fondo de emergencia\" (supervivencia). Son bolsas distintas.",
  "tip_076": "Vende lo que no uses en aplicaciones de segunda mano para financiar rápido tu primer mes de fondo de emergencia.",
  "tip_077": "No te compares con el estatus ajeno: tener 6 meses de gastos ahorrados vale más que lucir lujos financiados con deuda.",
  "tip_078": "El fondo de emergencia es tu paracaídas: hace que un despido sea solo un bache temporal y no una crisis familiar.",
  "tip_079": "Si tienes personas a tu cargo, un fondo de 6 meses es clave para asegurar la tranquilidad y estabilidad de tu hogar.",
  "tip_080": "Aunque ganes más dinero, mantén tus gastos fijos bajos para que tu fondo de emergencia sea más fácil de completar.",
  "tip_081": "Usa la app para identificar fugas de dinero y automatiza las transferencias que protegen e incrementan tu reserva.",
  "tip_082": "La resiliencia financiera empieza aquí: un fondo de emergencia te hace fuerte ante cualquier bache de la economía.",
  "tip_083": "No delegues tu seguridad en el Estado ni en terceros: nadie cuidará de tu fondo de supervivencia tanto como tú.",
  "tip_084": "Tener un fondo de emergencia es clave para poder invertir con la mente fría y ser paciente a largo plazo.",
  "tip_085": "Si vives con tus padres, aprovecha los bajos gastos para ahorrar y crear el fondo que te dará ventaja al independizarte.",
  "tip_086": "Un fondo de emergencia sólido evita que el miedo o las noticias alarmistas dicten tus decisiones financieras.",
  "tip_087": "El ahorro acumulado te permite afrontar las crisis laborales o personales con tranquilidad y margen de maniobra.",
  "tip_088": "No inviertas dinero que necesites para vivir a corto plazo. Ese capital debe reservarse en tu fondo de emergencia.",
  "tip_089": "Págate a ti primero: el fondo de emergencia es la prioridad que debes cubrir cada mes hasta completarlo.",
  "tip_090": "La sencillez es clave: una cuenta bancaria separada y segura es todo lo que necesitas para tu reserva de emergencia.",
  "tip_091": "La liquidez inmediata te protege de imprevistos menores que suelen ser la puerta de entrada a deudas destructivas.",
  "tip_092": "Diferencia \"deseo\" (ocio, ofertas) de \"necesidad\" (salud, casa). Tu fondo de emergencia solo se activa para lo segundo.",
  "tip_093": "En una buena gestión financiera, la seguridad de tu base siempre debe preceder a la inversión o especulación.",
  "tip_094": "Incluso con un patrimonio elevado, la reserva de liquidez inmediata para imprevistos nunca debe desaparecer.",
  "tip_095": "El ahorro para emergencias es el tapón de la bañera: sin él, tu esfuerzo por ganar más se pierde ante un problema serio.",
  "tip_096": "La estabilidad financiera es el primer paso para salir de la carrera de la rata y ser dueño de tu tiempo.",
  "tip_098": "Si compartes gastos en pareja, tened un fondo conjunto para proteger al hogar ante la pérdida de un ingreso.",
  "tip_099": "El fondo de emergencia te compra tiempo para formarte o cambiar de carrera si tu sector laboral se ve afectado.",
  "tip_100": "Tener 6 meses de gastos cubiertos es el mejor remedio contra el insomnio financiero y el estrés.",

  // P3 (Deudas y gamificación)
  "tip_101": "¡Prioridad absoluta! Antes de invertir, elimina cualquier deuda con intereses superiores al 7% para evitar fugas de capital.",
  "tip_102": "Identifica la 'deuda mala': préstamos para caprichos o bienes que pierden valor rápido. Te restan libertad y te atrapan.",
  "tip_103": "Entiende tu balance: la deuda buena financia activos que te traen ingresos; la mala consume tus recursos y te empobrece.",
  "tip_104": "Huye de las tarjetas de crédito o préstamos al consumo con altos intereses. Drenan tu riqueza y retrasan tu jubilación.",
  "tip_105": "Estrategia clave: pagar una deuda de tarjeta al 25% equivale a obtener una rentabilidad del 25% garantizada y sin riesgo.",
  "tip_106": "Inversión inteligente: usa deuda buena (como hipotecas de inversión) solo si se paga sola con los ingresos que genera.",
  "tip_107": "Cuidado con las tarjetas revolving: sus intereses del 20-27% son un bucle financiero destructivo. Cancélalas cuanto antes.",
  "tip_108": "Financiar un coche nuevo suele ser un error: pierde un 20% de valor al salir de la tienda y sigues pagando intereses.",
  "tip_109": "Regla de oro: si no es un activo productivo y no puedes pagarlo al contado, no lo compres con deuda de consumo.",
  "tip_110": "Método Avalancha: ordena tus deudas de mayor a menor interés y ataca primero la más cara para ahorrar más dinero.",
  "tip_111": "Método Bola de Nieve: ordena deudas por tamaño y paga la menor primero. La victoria rápida te motivará a seguir.",
  "tip_112": "Los intereses de deudas para inversión suelen ser deducibles. Úsalos para optimizar tu factura fiscal legalmente.",
  "tip_113": "Huye del pago aplazado. Fragmenta tu presupuesto y reduce silenciosamente tu capacidad de ahorro mensual.",
  "tip_114": "Evita cuentas con comisiones de mantenimiento y gastos bancarios inútiles. Se comen tu rentabilidad poco a poco.",
  "tip_115": "No te justifiques con el \"me lo merezco\" para gastar lo que te daría la libertad. La riqueza real es silenciosa.",
  "tip_116": "Para tu hipoteca, procura que la cuota no supere el 30% de tus ingresos netos ni el total sea mayor a 4 veces tu sueldo anual.",
  "tip_117": "Usa la deuda para multiplicar activos solo si el retorno de la inversión supera con creces el coste de los intereses.",
  "tip_118": "Mantén un fondo de emergencia para no tener que recurrir a préstamos caros o tarjetas ante cualquier imprevisto.",
  "tip_119": "Si tus ingresos aumentan, no aumentes tus deudas. Mantén gastos bajos y canaliza el dinero sobrante a inversión.",
  "tip_120": "Tener una nómina alta no te protege si gastas todo. Sin ahorro automático, estás a un paso de la vulnerabilidad total.",
  "tip_121": "Un buen hábito financiero es preferir un coche seminuevo de 3-5 años pagado al contado que uno nuevo a plazos.",
  "tip_122": "Antes de invertir en activos volátiles o de alto riesgo, asegúrate de no tener préstamos de consumo pendientes.",
  "tip_123": "No uses deuda para invertir en lo que no entiendes. Si no sabes explicar tu inversión en 30 segundos, no entres.",
  "tip_124": "En la deuda mala, el tiempo corre en tu contra; en la inversión, el tiempo multiplica tu patrimonio.",
  "tip_125": "Programa una transferencia automática a tu cuenta de ahorro nada más cobrar, antes de empezar a gastar.",
  "tip_126": "Las deudas de consumo te atan a trabajos que quizás no te gusten; la libertad se construye eliminando cuotas mensuales.",
  "tip_127": "Usa cuentas de ahorro seguras para tu fondo de reserva e imprevistos, manteniéndolo separado de tu cuenta de gastos.",
  "tip_128": "Compara las ofertas de al menos 3 bancos y negocia condiciones antes de contratar cualquier préstamo o hipoteca.",
  "tip_129": "El apalancamiento es un arma de doble filo: multiplica tus ganancias pero también tus pérdidas si el mercado cae.",
  "tip_130": "Usa el dinero de tus nuevos ahorros para rebalancear tu cartera de inversión en lugar de vender activos y pagar impuestos.",
  "tip_131": "La base del éxito financiero es el orden. La deuda mala es un síntoma de desorden en tus fundamentos personales.",
  "tip_132": "Amortizar deuda al principio del préstamo te ahorra muchos más intereses que al final. ¡Atácala lo antes posible!",
  "tip_133": "Dominas las deudas cuando usas el crédito únicamente para adquirir activos que generen flujos de caja positivos.",
  "tip_138": "Calcula el coste total de propiedad: no mires solo la cuota; suma seguros, mantenimiento e impuestos antes de comprar.",
  "tip_144": "No uses el dinero invertido para pagar deudas de consumo; utiliza tu ahorro mensual para liquidarlas paso a paso.",
  "tip_145": "Cada euro que ahorras en intereses bancarios es un euro que se multiplica a tu favor gracias al interés compuesto.",
  "tip_147": "Prefiere vivir en una zona económica antes que endeudarte por encima de tus posibilidades en una vivienda que no te renta.",

  // P4, P5, P6 y otros tips largos
  "tip_151": "La inflación es el impuesto de los no inversores. Tu dinero parado en el banco pierde valor cada año; ponlo a trabajar.",
  "tip_152": "El interés compuesto es la fuerza más poderosa: reinvertir tus ganancias genera intereses sobre intereses a largo plazo.",
  "tip_153": "Invierte de forma sencilla: los fondos indexados globales son ideales por sus bajos costes y su amplia diversificación.",
  "tip_154": "La renta variable a largo plazo bate al efectivo y a la renta fija. Ten paciencia y no te dejes asustar por bajadas puntuales.",
  "tip_155": "Invierte solo el dinero que no necesites en los próximos 5 años. Así evitarás vender con pérdidas en momentos malos.",
  "tip_156": "No intentes buscar la mejor acción del mercado. Compra un fondo indexado global y sé dueño del crecimiento mundial.",
  "tip_157": "El mejor momento para empezar a invertir fue hace diez años; el segundo mejor momento es hoy. El tiempo es tu mayor aliado.",
  "tip_158": "El ahorro es la base, pero la inversión es el motor de la riqueza. El dinero parado se devalúa; el invertido se multiplica.",
  "tip_159": "Huye de las inversiones complejas que no entiendas. La simplicidad suele ganar a la sofisticación en finanzas personales.",
  "tip_160": "Diversificar es tu único almuerzo gratis en finanzas: reparte tu dinero en distintos países y sectores para reducir riesgos.",
  "tip_161": "Minimiza las comisiones. Un 1% de diferencia en gastos de gestión puede comerse una gran parte de tu patrimonio en 30 años.",
  "tip_162": "Invertir con regularidad (DCA) reduce el riesgo de entrar en el peor momento y promedia tus costes de compra automáticamente.",
  "tip_163": "La bolsa no es un casino; es el reflejo de la economía y las empresas globales, que tienden a crecer a largo plazo.",
  "tip_164": "La cuenta remunerada protege tu fondo de emergencia de la inflación, dándote disponibilidad total y bajo riesgo.",
  "tip_165": "Evita el trading frecuente. Las comisiones y los impuestos derivados de comprar y vender a diario erosionan tus retornos.",
  "tip_166": "Construye tu cartera según tu perfil de riesgo: si no soportas ver caídas temporales, aumenta tu peso en renta fija.",
  "tip_167": "No inviertas por corazonadas o modas. Diseña una estrategia, escríbela y síguela con disciplina pase lo que pase.",
  "tip_168": "El efectivo es para el corto plazo (emergencias y compras cercanas); los activos de crecimiento son para el largo plazo.",
  "tip_169": "Crea una rutina de inversión automatizada y desentiéndete del ruido de las noticias diarias para ganar paz mental.",
  "tip_170": "Los dividendos reinvertidos aceleran el interés compuesto. Opta por fondos de acumulación para optimizar impuestos.",
  "tip_171": "Usa tus ahorros para hacer crecer el núcleo principal de tu cartera, que es el que te dará tranquilidad en el futuro.",
  "tip_173": "La inflación es silenciosa: si no rentabilizas tu dinero, cada año pierdes poder de compra aunque el saldo sea el mismo.",
  "tip_174": "Cualquiera puede aprender a invertir bien si dedica un mínimo de tiempo a entender el interés compuesto y la diversificación.",
  "tip_175": "Invertir es la mejor forma de proteger tus ahorros frente a la pérdida de valor constante de las monedas tradicionales.",
  "tip_176": "La constancia en la inversión bate al genio: es más rentable estar invertido a largo plazo que intentar adivinar el mercado.",
  "tip_177": "Los activos reales e invertidos capturan la inflación, convirtiendo la subida de precios en una revalorización de tu patrimonio.",
  "tip_179": "En periodos de 10 a 20 años, la probabilidad de ganar en renta variable diversificada es muy alta, batiendo al ahorro simple.",
  "tip_182": "Invertir en grandes empresas del mundo asegura que tu capital esté vinculado a los activos más rentables del mercado global.",
  "tip_184": "El ahorro constante debe ir de la mano de la inversión para que el esfuerzo de no gastar hoy se convierta en libertad mañana.",
  "tip_192": "Para multiplicar tu dinero: primero ahórralo, luego ten la disciplina de no gastarlo, y finalmente ponlo a invertir.",
  "tip_195": "No dejes que el miedo a la volatilidad te aleje de la rentabilidad: las oscilaciones son el precio de crecer a largo plazo.",
  "tip_196": "La educación financiera diferencia a quienes son esclavos de su nómina de quienes usan el dinero para comprar su libertad.",
  "tip_198": "El patrimonio se construye paso a paso: fondo de emergencia, base sólida de inversión y diversificación a largo plazo.",
  "tip_199": "El dinero es energía: si lo inviertes en activos productivos, se multiplicará en segundo plano sin requerir tu tiempo.",
  "tip_200": "Tu meta es la libertad de tiempo. El único camino es poseer activos que trabajen y generen rendimientos por ti las 24 horas.",

  // P5
  "tip_201": "Gasto intencional: sé tacaño con las cosas que no te importan y gasta en abundancia en lo que realmente te hace feliz.",
  "tip_202": "Traduce los precios a horas de trabajo. Si algo cuesta 100 € y ganas 10 € por hora, pregúntate si vale 10 horas de tu vida.",
  "tip_203": "Evita los gastos hormiga: ese café de especialidad diario o suscripciones sin usar suman miles de euros al año.",
  "tip_204": "Aplica la regla de las 24 horas antes de comprar un capricho: deja enfriar la emoción inicial y decide racionalmente.",
  "tip_205": "El presupuesto no es para limitarte; es una herramienta para darte permiso de gastar sin culpa en lo que de verdad valoras.",
  "tip_206": "Hacer la compra con una lista cerrada y sin hambre te ahorrará hasta un 20% en tu factura del supermercado.",
  "tip_207": "El estatus es caro e inútil: no te endeudes para impresionar a gente a la que le das igual. La libertad es el lujo real.",
  "tip_208": "Revisa tus suscripciones activas una vez al trimestre y cancela todo lo que no hayas utilizado el último mes.",
  "tip_209": "Planifica tus gastos grandes (viajes, seguros, regalos) con antelación, reservando una pequeña cantidad mensual específica.",
  "tip_210": "El ocio no tiene por qué ser caro. Busca alternativas gratuitas o de bajo coste que te aporten el mismo valor o disfrute.",
  "tip_211": "La riqueza real se mide en tiempo y activos: no sacrifiques tu libertad trabajando más solo para aparentar o pagar lo superfluo.",
  "tip_212": "Usa la regla 50/30/20: destina el 50% a necesidades básicas, el 30% a estilo de vida y el 20% a ahorro e inversión.",
  "tip_213": "Evita la presión social: gastar para impresionar a los demás es el camino más rápido para arruinar tu futuro financiero.",
  "tip_214": "Aprende a decir \"no\" a planes que no encajan en tu presupuesto. Los amigos de verdad respetarán y apoyarán tus prioridades.",
  "tip_215": "Compra coches seminuevos (3-5 años) para evitar la depreciación y procura que su coste no supere el 25% de tu salario anual.",
  "tip_216": "No dejes que ganar más se traduzca en una estructura de gastos fijos más pesada. Mantén tu vida simple y ligera de equipaje.",
  "tip_217": "Invierte en tu formación antes de comprar lujos. El conocimiento es el activo que mejor te protege frente a la inflación.",
  "tip_221": "Vive por debajo de tus posibilidades al inicio para crear el capital semilla que el interés compuesto multiplicará después.",
  "tip_222": "Huye de las trampas de rebajas: comprar algo que no necesitabas solo porque tiene descuento no es ahorrar, es gastar.",
  "tip_224": "Rodéate de personas que valoren la libertad y el ahorro sobre el consumo. Te ayudará a mantener el foco en tus metas.",
  "tip_228": "Si te das un capricho, págalo al contado y vigila que no descuadre tus objetivos de ahorro mensual.",
  "tip_229": "Prioriza experiencias y formación sobre objetos: la felicidad de un viaje o un aprendizaje dura más que la de un lujo físico.",
  "tip_231": "Recorta sin piedad los gastos que no te aporten valor real. Gestionar bien tu dinero exige ser implacable con lo superfluo.",
  "tip_232": "No gastes las ganancias de tus inversiones en lujos. Mantén ese dinero trabajando para acelerar el interés compuesto.",
  "tip_249": "No compres equipo profesional para un hobby antes de dominar la habilidad. Empieza con lo básico y ahorra la diferencia.",
  "tip_250": "Ley de Parkinson: tus gastos siempre subirán hasta alcanzar tus ingresos a menos que pongas límites automáticos de ahorro.",

  // P6
  "tip_251": "Controla tus emociones: el pánico y la euforia son los mayores enemigos de tus inversiones. Mantén la cabeza fría.",
  "tip_252": "La paciencia paga en finanzas. La riqueza sólida no se construye en un fin de semana, requiere constancia y años.",
  "tip_253": "Acepta la incertidumbre: los mercados fluctúan. Las caídas son el precio que se paga por obtener retornos superiores.",
  "tip_254": "¡No vendas por pánico! Vender en las caídas convierte pérdidas temporales en reales. Mantén tu plan y deja pasar el temporal.",
  "tip_255": "La gratificación aplazada es un superpoder financiero: saber esperar hoy te compra libertad y tranquilidad mañana.",
  "tip_256": "Domina tu ego. Aparentar riqueza te mantiene atrapado en deudas; la verdadera riqueza es invisible y da libertad.",
  "tip_257": "Ignora el ruido sensacionalista de los medios. Sus predicciones generan ansiedad; sigue tu estrategia a largo plazo.",
  "tip_258": "Desconfía de los pelotazos rápidos o rentabilidades garantizadas muy altas. Suelen ser el camino directo a estafas.",
  "tip_259": "El fondo de emergencia es tu escudo. Te da la paz necesaria para no tomar decisiones desesperadas en malos momentos.",
  "tip_260": "Evita el FOMO (miedo a quedarse fuera). No inviertas en activos solo porque están de moda o porque suben rápido.",
  "tip_261": "La inversión con éxito suele ser aburrida y constante. Si buscas adrenalina o emociones fuertes, no lo hagas con tus ahorros.",
  "tip_262": "Automatiza todo lo que puedas. Aportar de forma constante (DCA) elimina las dudas y el error humano de tu estrategia.",
  "tip_263": "Cuidado con la euforia: cuando todos se sienten genios financieros porque el mercado sube, es hora de ser prudente.",
  "tip_264": "Enfría tu cerebro con una regla de espera antes de un gasto impulsivo. Si en unos días no te importa, no lo compres.",
  "tip_265": "No intentes adivinar cuándo comprar o vender en el momento perfecto. Estar invertido a largo plazo es mucho más rentable.",
  "tip_266": "Si una inversión te quita el sueño, reduce el riesgo. Tu paz mental siempre debe estar por delante de la rentabilidad.",
  "tip_267": "¡Págate primero! Aparta tus ahorros nada más cobrar. Si esperas a final de mes, tus impulsos se lo habrán gastado.",
  "tip_268": "La humildad protege tus finanzas. Reconocer un error a tiempo y rectificar evita que el agujero de tu bolsillo aumente.",
  "tip_269": "Domina tus impulsos. La publicidad está diseñada para que gastes; ten un plan claro para mantener tu soberanía financiera.",
  "tip_270": "No gastes para compensar el estrés o la frustración. El consumo emocional da alivio breve pero daña tu futuro.",
  "tip_271": "Mira las crisis del mercado como rebajas. Si la economía progresa, una caída es una buena oportunidad de compra.",
  "tip_272": "Diferencia precio de valor. El precio es lo que pagas hoy; el valor es lo que esa adquisición te aporta a largo plazo.",
  "tip_273": "No te compares con los estilos de vida de las redes sociales. Suelen ser un espejismo financiado con deudas.",
  "tip_274": "La constancia vence al talento. En finanzas, gana el que es capaz de mantener el rumbo y no abandonar en los baches.",
  "tip_275": "Establece reglas sencillas para tus inversiones. Tener un plan te da paz y evita que improvises bajo los efectos del miedo.",
  "tip_277": "El apalancamiento y las deudas de consumo restan opciones de futuro. Evítalos para no vivir bajo una presión constante.",
  "tip_278": "Habla de dinero con naturalidad en el hogar. La comunicación y transparencia mejoran la toma de decisiones familiares.",
  "tip_279": "No operes con tus inversiones por aburrimiento o diversión. Tu dinero debe crecer de forma aburrida y silenciosa.",
  "tip_280": "La volatilidad es el precio de la entrada en renta variable para batir a la inflación. Aprende a convivir con ella.",
  "tip_282": "No te enamores de ningún activo. Si tu tesis inicial falla o el activo ya no aporta valor, deshazte de él con frialdad.",
  "tip_283": "Aprende de tu propia experiencia. Gestionar tus aciertos y pérdidas forja tu carácter y criterio como ahorrador.",
  "tip_284": "Cuidado con gurús financieros. Nadie sabe el futuro; tu mejor defensa es tu formación, criterio y escepticismo.",
  "tip_285": "La envidia financiera es tóxica. Que otros ganen rápido no significa que tu plan a largo plazo sea incorrecto.",
  "tip_286": "No midas tu valor personal por tu saldo bancario. Separar tu identidad del dinero te permitirá gestionarlo sin miedos.",
  "tip_287": "Sé optimista sobre el futuro pero realista con tus números. La fe sin constancia ni hábitos es solo una fantasía.",
  "tip_288": "Evita la parálisis por análisis. Es mejor empezar hoy con un plan sencillo e ir aprendiendo que buscar la perfección.",
  "tip_289": "Ante ingresos inesperados, aplica un tiempo de espera. No gastes ni inviertas nada hasta enfriar la euforia inicial.",
  "tip_290": "Rodéate de personas con hábitos financieros sanos. Un entorno tóxico puede incitarte a tomar malas decisiones.",
  "tip_291": "No busques validación externa con tus compras. La verdadera libertad empieza cuando dejas de necesitar aparentar.",
  "tip_292": "Aprende a admitir tus pérdidas rápido. No mantengas malas inversiones por orgullo o para no admitir el error.",
  "tip_293": "Ahorrar es un hábito, como ir al gimnasio. Superar los primeros meses es lo más difícil, luego sale solo.",
  "tip_294": "Usa cortafuegos emocionales: si sientes que el miedo o la avaricia te controlan, apaga la pantalla y no operes.",
  "tip_295": "Prepárate para el invierno financiero: mantén una parte de liquidez e invierte con cabeza cuando las cosas vayan bien.",
  "tip_296": "La economía global crece a largo plazo gracias al progreso humano. No te bajes del tren ante baches geopolíticos.",
  "tip_297": "Tu formación es tu activo más valioso. El conocimiento financiero es lo único que ninguna crisis te puede quitar.",
  "tip_298": "Sé un creador de activos, no solo un consumidor. Valora más poseer lo que produce que gastar en lo que desaparece.",
  "tip_299": "No te lamentes por errores del pasado. Míralos como lecciones baratas para optimizar tu salud financiera presente.",
  "tip_300": "La meta final es la paz mental. Si tu estrategia te estresa, simplifícala. La constancia gana a la complejidad."
};

let modifiedCount = 0;

tips = tips.map(t => {
  if (overrides[t.id]) {
    t.texto_corto = overrides[t.id];
    modifiedCount++;
  } else {
    // Si no está sobreescrito manualmente, aplicamos reglas heurísticas generales para pulir el texto
    let text = t.texto_corto;
    
    // Quitar términos gamer generales de redacción
    text = text.replace(/Boss de las Tarjetas/gi, "Peligro de las Tarjetas");
    text = text.replace(/Modo Pro Activado:/gi, "Estrategia avanzada:");
    text = text.replace(/Debuff/gi, "peligro");
    text = text.replace(/un 'buff' de/gi, "un empuje de");
    text = text.replace(/game over/gi, "problemas financieros graves");
    text = text.replace(/jugadores expertos/gi, "ahorradores experimentados");
    text = text.replace(/multiplicador de daño/gi, "sobrecoste muy elevado");
    text = text.replace(/El error es parte del nivel/gi, "Errar es parte del aprendizaje");
    
    // Acortar si es largo eliminando oraciones finales redundantes si miden más de 130
    if (text.length > 130) {
      const parts = text.split('. ');
      if (parts.length > 1) {
        // Probamos quitando la última frase
        const shortened = parts.slice(0, -1).join('. ') + '.';
        if (shortened.length <= 130 && shortened.length > 40) {
          text = shortened;
          modifiedCount++;
        }
      }
    }
    
    t.texto_corto = text;
  }
  return t;
});

// Comprobar que ningún tip supere ahora los 130 caracteres y mostrar estadísticas
let remainingLong = 0;
tips.forEach(t => {
  if (t.texto_corto.length > 130) {
    remainingLong++;
    console.log(`WARNING: Tip ${t.id} still has ${t.texto_corto.length} chars: "${t.texto_corto}"`);
  }
});

fs.writeFileSync(tipsPath, JSON.stringify(tips, null, 2), 'utf8');
console.log(`Successfully processed tips. Modified/shortened: ${modifiedCount}. Remaining tips > 130 chars: ${remainingLong}`);
