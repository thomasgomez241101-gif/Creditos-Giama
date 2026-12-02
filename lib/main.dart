// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const CotizadorFiatApp());
}

// FORMATEADOR NATIVO DE MILES CON PUNTOS
class MilesTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    String cleanText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanText.isEmpty) return const TextEditingValue();

    String formatted = cleanText.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class CotizadorFiatApp extends StatelessWidget {
  const CotizadorFiatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Creditos Giama',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF4F6F9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD3141F),
          primary: const Color(0xFFD3141F),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const PantallaCotizador(),
    );
  }
}

// MODELOS DE DATOS
class PlanCredito {
  final String nombre;
  final double? topeFijo;
  final double? porcentajeTope;
  final double multiplicadorGastos;
  final List<String>? modelosPermitidos;
  final List cuotas;

  PlanCredito({
    required this.nombre,
    this.topeFijo,
    this.porcentajeTope,
    required this.multiplicadorGastos,
    this.modelosPermitidos,
    required this.cuotas,
  });
}

class VersionFiat {
  final String nombre;
  final double precioLista;

  VersionFiat(this.nombre, this.precioLista);
}

class ModeloFiat {
  final String nombre;
  final List<VersionFiat> versiones;

  ModeloFiat(this.nombre, this.versiones);
}

class PantallaCotizador extends StatefulWidget {
  const PantallaCotizador({super.key});

  @override
  State<PantallaCotizador> createState() => _PantallaCotizadorState();
}

class _PantallaCotizadorState extends State<PantallaCotizador> {
  // BASE DE DATOS DE PLANES (FIAT CRÉDITO DIC-2026 + USADOS 100% OFICIALES)
  final List<PlanCredito> planes = [
    PlanCredito(
      nombre: 'C. FIJA 18M 0% (Apto Taxi, Remís y Apps)',
      topeFijo: 18000000,
      multiplicadorGastos: 1.15353558657,
      cuotas: [
        {'plazo': 18, 'coeficiente': 56.22, 'tna': '0%'},
        {'plazo': 24, 'coeficiente': 48.95, 'tna': '10.9%'},
        {'plazo': 36, 'coeficiente': 41.58, 'tna': '20.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'C. FIJA 24M 0%',
      topeFijo: 24000000,
      multiplicadorGastos: 1.15353558657,
      cuotas: [
        {'plazo': 12, 'coeficiente': 84.33, 'tna': '0%'},
        {'plazo': 18, 'coeficiente': 62.40, 'tna': '9.9%'},
        {'plazo': 24, 'coeficiente': 54.14, 'tna': '18.9%'},
        {'plazo': 36, 'coeficiente': 45.76, 'tna': '26.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'C. FIJA 28M 0%',
      topeFijo: 28000000,
      multiplicadorGastos: 1.16986429574,
      modelosPermitidos: ['CRONOS', 'PULSE', 'FASTBACK', 'TORO'],
      cuotas: [
        {'plazo': 12, 'coeficiente': 84.33, 'tna': '0%'},
        {'plazo': 18, 'coeficiente': 56.22, 'tna': '0%'},
        {'plazo': 24, 'coeficiente': 50.23, 'tna': '12.9%'},
        {'plazo': 36, 'coeficiente': 40.89, 'tna': '19.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'UVA 30M 0%',
      topeFijo: 30000000,
      multiplicadorGastos: 1.16986429574,
      cuotas: [
        {'plazo': 12, 'coeficiente': 84.33, 'tna': '0%'},
        {'plazo': 18, 'coeficiente': 56.22, 'tna': '0%'},
        {'plazo': 24, 'coeficiente': 42.17, 'tna': '0%'},
        {'plazo': 36, 'coeficiente': 29.87, 'tna': '2.9%'},
        {'plazo': 48, 'coeficiente': 24.71, 'tna': '5.9%'},
        {'plazo': 60, 'coeficiente': 23.11, 'tna': '9.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'C. FIJA TITANO 35M',
      topeFijo: 35000000,
      multiplicadorGastos: 1.137656427,
      modelosPermitidos: ['TITANO'],
      cuotas: [
        {'plazo': 12, 'coeficiente': 86.15, 'tna': '2.9%'},
        {'plazo': 18, 'coeficiente': 66.24, 'tna': '15.9%'},
        {'plazo': 24, 'coeficiente': 56.79, 'tna': '22.9%'},
        {'plazo': 36, 'coeficiente': 47.90, 'tna': '29.9%'},
        {'plazo': 48, 'coeficiente': 43.64, 'tna': '32.9%'},
        {'plazo': 60, 'coeficiente': 41.64, 'tna': '34.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'UVA TITANO 15M',
      topeFijo: 15000000,
      multiplicadorGastos: 1.1376564,
      modelosPermitidos: ['TITANO'],
      cuotas: [
        {'plazo': 18, 'coeficiente': 59.88, 'tna': '5.9%'},
        {'plazo': 24, 'coeficiente': 52.17, 'tna': '15.9%'},
        {'plazo': 36, 'coeficiente': 43.65, 'tna': '23.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'TRADICIONAL 10%',
      porcentajeTope: 0.80,
      multiplicadorGastos: 1.13765642775,
      cuotas: [
        {'plazo': 12, 'coeficiente': 100.98, 'tna': '25.9%'},
        {'plazo': 18, 'coeficiente': 77.50, 'tna': '32.9%'},
        {'plazo': 24, 'coeficiente': 65.71, 'tna': '35.9%'},
        {'plazo': 36, 'coeficiente': 55.28, 'tna': '39.9%'},
        {'plazo': 48, 'coeficiente': 50.71, 'tna': '41.9%'},
        {'plazo': 60, 'coeficiente': 49.13, 'tna': '43.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'TRADICIONAL 15%',
      porcentajeTope: 0.80,
      multiplicadorGastos: 1.22174709835,
      cuotas: [
        {'plazo': 12, 'coeficiente': 94.44, 'tna': '15.9%'},
        {'plazo': 18, 'coeficiente': 72.13, 'tna': '24.9%'},
        {'plazo': 24, 'coeficiente': 61.54, 'tna': '29.9%'},
        {'plazo': 36, 'coeficiente': 52.28, 'tna': '35.9%'},
        {'plazo': 48, 'coeficiente': 48.32, 'tna': '38.9%'},
        {'plazo': 60, 'coeficiente': 45.75, 'tna': '39.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'UVA 10%',
      porcentajeTope: 0.70,
      multiplicadorGastos: 1.13765642775,
      cuotas: [
        {'plazo': 12, 'coeficiente': 87.41, 'tna': '4.9%'},
        {'plazo': 24, 'coeficiente': 50.88, 'tna': '13.9%'},
        {'plazo': 36, 'coeficiente': 38.87, 'tna': '16.9%'},
        {'plazo': 48, 'coeficiente': 32.67, 'tna': '17.9%'},
        {'plazo': 60, 'coeficiente': 28.64, 'tna': '17.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'UVA 15%',
      porcentajeTope: 0.70,
      multiplicadorGastos: 1.22174709835,
      cuotas: [
        {'plazo': 12, 'coeficiente': 84.33, 'tna': '0%'},
        {'plazo': 24, 'coeficiente': 47.68, 'tna': '8.9%'},
        {'plazo': 36, 'coeficiente': 37.53, 'tna': '14.9%'},
        {'plazo': 48, 'coeficiente': 31.29, 'tna': '15.9%'},
        {'plazo': 60, 'coeficiente': 27.92, 'tna': '16.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'UVA STANDARD',
      porcentajeTope: 0.70,
      multiplicadorGastos: 1.0,
      cuotas: [
        {'plazo': 12, 'coeficiente': 100.32, 'tna': '24.9%'},
        {'plazo': 24, 'coeficiente': 58.14, 'tna': '24.9%'},
        {'plazo': 36, 'coeficiente': 44.35, 'tna': '24.9%'},
        {'plazo': 48, 'coeficiente': 37.66, 'tna': '24.9%'},
        {'plazo': 60, 'coeficiente': 33.79, 'tna': '24.9%'},
      ],
    ),
    // --- PLANES DE USADOS (EXACTOS SEGÚN EXCEL OFICIAL) ---
    PlanCredito(
      nombre: 'USADO CTA FIJA 10M',
      topeFijo: 10000000,
      multiplicadorGastos: 1.13765642775,
      cuotas: [
        {'plazo': 12, 'coeficiente': 87.41, 'tna': '4.9%'},
        {'plazo': 18, 'coeficiente': 64.31, 'tna': '12.9%'},
        {'plazo': 24, 'coeficiente': 56.79, 'tna': '22.9%'},
        {'plazo': 36, 'coeficiente': 47.90, 'tna': '29.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'USADO UVA 15M',
      topeFijo: 15000000,
      multiplicadorGastos: 1.13765642775,
      cuotas: [
        {'plazo': 12, 'coeficiente': 84.33, 'tna': '0%'},
        {'plazo': 24, 'coeficiente': 46.43, 'tna': '6.9%'},
        {'plazo': 36, 'coeficiente': 34.27, 'tna': '9.9%'},
      ],
    ),
    PlanCredito(
      nombre: 'USADO FIJA TRADICIONAL',
      porcentajeTope: 0.70,
      multiplicadorGastos: 1.13765642775,
      cuotas: [
        {'plazo': 12, 'coeficiente': 100.71, 'tna': '25.5%'},
        {'plazo': 18, 'coeficiente': 75.88, 'tna': '30.5%'},
        {'plazo': 24, 'coeficiente': 64.73, 'tna': '34.5%'},
        {'plazo': 36, 'coeficiente': 54.22, 'tna': '38.5%'},
        {'plazo': 48, 'coeficiente': 48.79, 'tna': '39.5%'},
        {'plazo': 60, 'coeficiente': 47.09, 'tna': '41.5%'},
      ],
    ),
    PlanCredito(
      nombre: 'USADO UVA TRADICIONAL',
      porcentajeTope: 0.70,
      multiplicadorGastos: 1.13765642775,
      cuotas: [
        {'plazo': 12, 'coeficiente': 88.05, 'tna': '5.9%'},
        {'plazo': 24, 'coeficiente': 50.87, 'tna': '13.9%'},
        {'plazo': 36, 'coeficiente': 38.87, 'tna': '16.9%'},
        {'plazo': 48, 'coeficiente': 33.37, 'tna': '18.9%'},
        {'plazo': 60, 'coeficiente': 29.35, 'tna': '18.9%'},
      ],
    ),
  ];

  // CATÁLOGO 0KM (LISTA DE PRECIOS DICIEMBRE 2026)
  final List<ModeloFiat> catalogo = [
    ModeloFiat('MOBI', [VersionFiat('TREEKING 1.0', 31540000)]),
    ModeloFiat('ARGO', [
      VersionFiat('DRIVE 1.3 MT', 38570000),
      VersionFiat('DRIVE 1.3 CVT', 40220000),
    ]),
    ModeloFiat('600', [VersionFiat('HYBRID 1.2 eDCT', 49340000)]),
    ModeloFiat('CRONOS', [
      VersionFiat('LIKE 1.3', 40400000),
      VersionFiat('DRIVE 1.3 DRIVE PLUS', 42460000),
      VersionFiat('DRIVE 1.3 CVT', 48460000),
      VersionFiat('PRECISION CVT 1.3', 49020000),
    ]),
    ModeloFiat('PULSE', [
      VersionFiat('DRIVE 1.3 MT', 48460000),
      VersionFiat('DRIVE 1.3 CVT', 49150000),
      VersionFiat('AUDACE 1.0 CVT', 51550000),
      VersionFiat('IMPETUS 1.0 CVT', 53320000),
      VersionFiat('ABARTH TURBO 270 AT6', 54310000),
    ]),
    ModeloFiat('FASTBACK', [
      VersionFiat('TURBO 270 AT6', 59850000),
      VersionFiat('ABARTH TURBO 270 AT6', 60310000),
    ]),
    ModeloFiat('FIORINO', [VersionFiat('ENDURANCE 1.3', 38040000)]),
    ModeloFiat('STRADA', [
      VersionFiat('FREEDOM CS 1.3 MT', 41300000),
      VersionFiat('FREEDOM CD 1.3 MT', 48820000),
      VersionFiat('VOLCANO 1.3 CVT', 51100000),
      VersionFiat('ULTRA 1.0 CVT', 57060000),
    ]),
    ModeloFiat('TORO', [
      VersionFiat('FREEDOM 1.3 T 4X2', 61430000),
      VersionFiat('VOLCANO 1.3 T 4X2', 66300000),
      VersionFiat('VOLCANO 2.2 4X4 TD', 69390000),
    ]),
    ModeloFiat('TITANO', [
      VersionFiat('ENDURANCE MT 4X4', 65470000),
      VersionFiat('FREEDOM MT 4X4', 72080000),
      VersionFiat('FREEDOM PLUS AT 4X4', 72510000),
      VersionFiat('RANCH AT 4X4', 75990000),
    ]),
  ];

  late PlanCredito planSeleccionado;
  late ModeloFiat modeloSeleccionado;
  late VersionFiat versionSeleccionada;

  final _usadoNombreController = TextEditingController(text: '');
  final _precioController = TextEditingController(text: '0');
  final _gastosController = TextEditingController(text: '0');
  final _usadoController = TextEditingController(text: '0');
  final _efectivoController = TextEditingController(text: '0');

  String anioSeleccionadoUsado = '2024';

  double precioVentaAuto = 0;
  double saldoAFinanciar = 0;
  double gastosPrenda = 0;
  double totalASolicitar = 0;
  double topeRealCalculado = 0;

  List<String> get aniosDisponiblesUsados {
    if (planSeleccionado.nombre.contains('CTA FIJA 10M') || planSeleccionado.nombre.contains('UVA 15M')) {
      return ['2026', '2025', '2024', '2023', '2022', '2021'];
    } else {
      return ['2026', '2025', '2024', '2023', '2022', '2021', '2020', '2019', '2018', '2017'];
    }
  }

  List<ModeloFiat> get modelosVisibles {
    if (planSeleccionado.modelosPermitidos == null) {
      return catalogo;
    }
    return catalogo.where((m) => planSeleccionado.modelosPermitidos!.contains(m.nombre)).toList();
  }

  @override
  void initState() {
    super.initState();
    planSeleccionado = planes.firstWhere((p) => p.nombre.contains('UVA 30M 0%'));
    modeloSeleccionado = modelosVisibles.firstWhere((m) => m.nombre == 'ARGO', orElse: () => modelosVisibles.first);
    versionSeleccionada = modeloSeleccionado.versiones.first;

    _precioController.text = '28.900.000';
    _gastosController.text = '3.000.000';
    _efectivoController.text = '5.000.000';

    _precioController.addListener(_calcular);
    _gastosController.addListener(_calcular);
    _usadoController.addListener(_calcular);
    _efectivoController.addListener(_calcular);
    _calcular();
  }

  double _parseInput(String text) {
    String clean = text.replaceAll('.', '').trim();
    return double.tryParse(clean) ?? 0;
  }

  bool get esPlanUsado => planSeleccionado.nombre.toUpperCase().contains('USADO');

  void _verificarYAjustarAnios() {
    List<String> validos = aniosDisponiblesUsados;
    if (!validos.contains(anioSeleccionadoUsado)) {
      anioSeleccionadoUsado = validos.first;
    }
  }

  void _calcular() {
    precioVentaAuto = _parseInput(_precioController.text);

    double gastos;

    if (esPlanUsado) {
      gastos = precioVentaAuto * 0.08;
      String transStr = gastos.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
      if (_gastosController.text != transStr) {
        _gastosController.value = TextEditingValue(
          text: transStr,
          selection: TextSelection.collapsed(offset: transStr.length),
        );
      }
    } else {
      gastos = _parseInput(_gastosController.text);
    }

    double usado = _parseInput(_usadoController.text);
    double efectivo = _parseInput(_efectivoController.text);

    setState(() {
      saldoAFinanciar = (precioVentaAuto + gastos) - (usado + efectivo);
      if (saldoAFinanciar < 0) saldoAFinanciar = 0;

      totalASolicitar = saldoAFinanciar * planSeleccionado.multiplicadorGastos;
      gastosPrenda = totalASolicitar - saldoAFinanciar;

      double valorListaReferencia = esPlanUsado ? precioVentaAuto : versionSeleccionada.precioLista;

      double porcentajeAplicable = planSeleccionado.porcentajeTope ?? 0.80;

      if (esPlanUsado && (planSeleccionado.nombre.contains('TRADICIONAL'))) {
        int anioInt = int.tryParse(anioSeleccionadoUsado) ?? 2024;
        if (anioInt < 2021) {
          porcentajeAplicable = 0.50;
        }
      }

      double topePorLista = valorListaReferencia * porcentajeAplicable;

      if (planSeleccionado.topeFijo != null) {
        topeRealCalculado = min(planSeleccionado.topeFijo!, topePorLista > 0 ? topePorLista : double.infinity);
      } else {
        topeRealCalculado = topePorLista;
      }
    });
  }

  String formatoMoneda(double valor) {
    return '\$${valor.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  // GENERACIÓN Y EXPORTACIÓN A PDF
  Future<void> _generarYCompartirPdf() async {
    final pdf = pw.Document();

    final redColor = PdfColor.fromHex('#D3141F');
    final darkColor = PdfColor.fromHex('#1A1A1A');
    final greyColor = PdfColor.fromHex('#666666');
    final now = DateTime.now();
    final fechaStr = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    bool esUsadoPdf = esPlanUsado;
    String nombreUsadoTexto = _usadoNombreController.text.trim().isEmpty ? 'VEHÍCULO USADO' : _usadoNombreController.text.trim().toUpperCase();
    String nombreVehiculoPdf = esUsadoPdf
        ? '$nombreUsadoTexto ($anioSeleccionadoUsado)'
        : '${modeloSeleccionado.nombre} - ${versionSeleccionada.nombre}';

    double gastosMostrados = esUsadoPdf ? (precioVentaAuto * 0.08) : _parseInput(_gastosController.text);
    bool esAptoTaxiRemis = planSeleccionado.nombre.contains('Apto Taxi');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // ENCABEZADO
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('FIAT GIAMA', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: redColor)),
                      pw.Text('Sucursal Mataderos', style: pw.TextStyle(fontSize: 12, color: greyColor)),
                    ],
                  ),
                  pw.Text('Fecha: $fechaStr', style: pw.TextStyle(fontSize: 10, color: greyColor)),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(thickness: 1, color: redColor),
              pw.SizedBox(height: 10),

              pw.Text('COTIZACIÓN DE FINANCIACIÓN PRENDARIA', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: darkColor)),
              pw.SizedBox(height: 12),

              if (esAptoTaxiRemis) ...[
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#F0FFF0'),
                    borderRadius: pw.BorderRadius.circular(4),
                    border: pw.Border.all(color: PdfColor.fromHex('#2E7D32'), width: 1),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Text('✔', style: pw.TextStyle(color: PdfColor.fromHex('#2E7D32'), fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(width: 8),
                      pw.Text(
                        '¡Apto para taxi, remís y choferes de apps!',
                        style: pw.TextStyle(color: PdfColor.fromHex('#2E7D32'), fontWeight: pw.FontWeight.bold, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 12),
              ],

              // VEHÍCULO
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#F4F6F9'),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(esUsadoPdf ? 'Vehículo Usado (Año):' : 'Modelo / Versión:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                    pw.Text(nombreVehiculoPdf, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11, color: redColor)),
                  ],
                ),
              ),

              pw.SizedBox(height: 16),

              // DESGLOSE OPERACIÓN
              pw.Text('Detalle de la Operación:', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: greyColor)),
              pw.SizedBox(height: 6),
              _buildPdfRow('Precio Venta Pactado:', formatoMoneda(precioVentaAuto)),
              _buildPdfRow(esUsadoPdf ? 'Transferencia:' : 'Gastos (Flete / Patentamiento):', formatoMoneda(gastosMostrados)),
              _buildPdfRow('Toma de Usado:', formatoMoneda(_parseInput(_usadoController.text))),
              _buildPdfRow('Anticipo Efectivo:', formatoMoneda(_parseInput(_efectivoController.text))),
              pw.Divider(thickness: 0.5, color: PdfColors.grey400),
              _buildPdfRow('Saldo a Financiar:', formatoMoneda(saldoAFinanciar)),
              _buildPdfRow('Gastos Otorgamiento / Prenda:', formatoMoneda(gastosPrenda)),
              pw.SizedBox(height: 10),

              // TOTAL SOLICITADO
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: pw.BoxDecoration(color: darkColor, borderRadius: pw.BorderRadius.circular(4)),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('TOTAL SOLICITADO (${planSeleccionado.nombre}):', style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text(formatoMoneda(totalASolicitar), style: pw.TextStyle(color: redColor, fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),

              pw.SizedBox(height: 24),

              // TABLA DE CUOTAS
              pw.Text('PROYECCIÓN DE CUOTAS', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: darkColor)),
              pw.SizedBox(height: 8),

              pw.Table.fromTextArray(
                headers: ['Plazo', 'TNA', 'Valor Cuota Estimada'],
                data: planSeleccionado.cuotas.map((cuota) {
                  final valorCuota = totalASolicitar * (cuota['coeficiente'] / 1000);
                  return [
                    '${cuota['plazo']} Meses',
                    '${cuota['tna']}',
                    formatoMoneda(valorCuota),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
                headerDecoration: pw.BoxDecoration(color: redColor),
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellAlignment: pw.Alignment.centerLeft,
              ),

              pw.Spacer(),

              // PIE DE PÁGINA
              pw.Divider(thickness: 0.5, color: PdfColors.grey400),
              pw.SizedBox(height: 4),
              pw.Text(
                '* Presupuesto sujeto a aprobación crediticia de Fiat Crédito. Los valores presentados son de carácter orientativo.',
                style: pw.TextStyle(fontSize: 8, color: greyColor, fontStyle: pw.FontStyle.italic),
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'Presupuesto_Fiat_Giama_${esUsadoPdf ? "Usado" : modeloSeleccionado.nombre}.pdf',
    );
  }

  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCompactInput(String label, TextEditingController controller, {bool readOnly = false, bool isText = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: readOnly ? const Color(0xFFD3141F) : const Color(0xFF666666)),
            ),
          ),
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: controller,
                readOnly: readOnly,
                keyboardType: isText ? TextInputType.text : TextInputType.number,
                textAlign: isText ? TextAlign.left : TextAlign.right,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: readOnly ? const Color(0xFFD3141F) : Colors.black87),
                inputFormatters: isText
                    ? []
                    : [
                        FilteringTextInputFormatter.digitsOnly,
                        MilesTextInputFormatter(),
                      ],
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                  filled: true,
                  fillColor: readOnly ? const Color(0xFFFFF5F5) : Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: BorderSide(color: readOnly ? const Color(0xFFD3141F).withOpacity(0.3) : Colors.grey.shade300, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: const BorderSide(color: Color(0xFFD3141F), width: 1),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool usadoActual = esPlanUsado;
    _verificarYAjustarAnios();

    bool excedeTope = totalASolicitar > topeRealCalculado && topeRealCalculado > 0;
    double diferenciaFavor = topeRealCalculado - totalASolicitar;

    double porcentajeAplicable = planSeleccionado.porcentajeTope ?? 0.80;
    if (usadoActual && planSeleccionado.nombre.contains('TRADICIONAL')) {
      int anioInt = int.tryParse(anioSeleccionadoUsado) ?? 2024;
      if (anioInt < 2021) porcentajeAplicable = 0.50;
    }

    double valorListaReferencia = usadoActual ? precioVentaAuto : versionSeleccionada.precioLista;
    double topePorLista = valorListaReferencia * porcentajeAplicable;
    double topeFijo = planSeleccionado.topeFijo ?? double.infinity;
    bool limiteEsPorLista = topePorLista < topeFijo;

    bool esAptoTaxiRemis = planSeleccionado.nombre.contains('Apto Taxi');

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(55.0),
        child: AppBar(
          elevation: 1,
          shadowColor: Colors.black12,
          backgroundColor: Colors.white,
          centerTitle: true,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('FIAT', style: TextStyle(color: Color(0xFFD3141F), fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.5)),
              const SizedBox(width: 4),
              Text('GIAMA', style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600, fontSize: 20)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined, color: Color(0xFFD3141F)),
              onPressed: _generarYCompartirPdf,
              tooltip: 'Exportar PDF',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _generarYCompartirPdf,
        backgroundColor: const Color(0xFFD3141F),
        icon: const Icon(Icons.share_outlined, color: Colors.white),
        label: const Text('COMPARTIR PDF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('LÍNEA DE FINANCIACIÓN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.black54, letterSpacing: 0.5)),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: DropdownButtonFormField<PlanCredito>(
                isExpanded: true,
                value: planSeleccionado,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.black87),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFD3141F))),
                ),
                items: planes.map((PlanCredito plan) {
                  return DropdownMenuItem<PlanCredito>(
                    value: plan,
                    child: Text(plan.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                  );
                }).toList(),
                onChanged: (PlanCredito? nuevoPlan) {
                  if (nuevoPlan != null) {
                    setState(() {
                      planSeleccionado = nuevoPlan;
                      if (!modelosVisibles.contains(modeloSeleccionado)) {
                        modeloSeleccionado = modelosVisibles.first;
                        versionSeleccionada = modeloSeleccionado.versiones.first;
                      }
                      _calcular();
                    });
                  }
                },
              ),
            ),

            if (esAptoTaxiRemis) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FFF0),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF2E7D32), width: 1),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32), size: 24),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '¡Apto para taxi, remís y choferes de apps!',
                        style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            if (usadoActual) ...[
              _buildCompactInput('Vehículo Usado', _usadoNombreController, isText: true),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      flex: 2,
                      child: Text(
                        'Año',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF666666)),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 40,
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: anioSeleccionadoUsado,
                          icon: const Icon(Icons.arrow_drop_down, color: Colors.black87, size: 20),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                            filled: true,
                            fillColor: Colors.white,
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFFD3141F))),
                          ),
                          items: aniosDisponiblesUsados.map((String anio) {
                            return DropdownMenuItem<String>(
                              value: anio,
                              child: Text(anio, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
                            );
                          }).toList(),
                          onChanged: (String? nuevoAnio) {
                            if (nuevoAnio != null) {
                              setState(() {
                                anioSeleccionadoUsado = nuevoAnio;
                                _calcular();
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('MODELO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.black54, letterSpacing: 0.5)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 48,
                          child: DropdownButtonFormField<ModeloFiat>(
                            isExpanded: true,
                            value: modeloSeleccionado,
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.black87),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFD3141F))),
                            ),
                            items: modelosVisibles.map((ModeloFiat modelo) {
                              return DropdownMenuItem<ModeloFiat>(
                                value: modelo,
                                child: Text(modelo.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
                              );
                            }).toList(),
                            onChanged: (ModeloFiat? nuevoModelo) {
                              if (nuevoModelo != null) {
                                setState(() {
                                  modeloSeleccionado = nuevoModelo;
                                  versionSeleccionada = nuevoModelo.versiones.first;
                                  _calcular();
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('VERSIÓN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.black54, letterSpacing: 0.5)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 48,
                          child: DropdownButtonFormField<VersionFiat>(
                            isExpanded: true,
                            value: versionSeleccionada,
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.black87),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFD3141F))),
                            ),
                            items: modeloSeleccionado.versiones.map((VersionFiat version) {
                              return DropdownMenuItem<VersionFiat>(
                                value: version,
                                child: Text(version.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black87), overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (VersionFiat? nuevaVersion) {
                              if (nuevaVersion != null) {
                                setState(() {
                                  versionSeleccionada = nuevaVersion;
                                  _calcular();
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.only(bottom: 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1)),
              ),
              child: Column(
                children: [
                  _buildCompactInput('Precio Venta Pactado', _precioController),
                  _buildCompactInput(
                    usadoActual ? 'Transferencia' : 'Gastos (Flete/Pat.)',
                    _gastosController,
                    readOnly: usadoActual,
                  ),
                  _buildCompactInput('Toma de Usado', _usadoController),
                  _buildCompactInput('Anticipo Efectivo', _efectivoController),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // CARTEL DE ALERTA O DE MARGEN A FAVOR
            if (excedeTope)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F0),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFD3141F), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFD3141F), size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        limiteEsPorLista
                            ? '¡Atención! El total a solicitar (${formatoMoneda(totalASolicitar)}) supera el límite del ${(porcentajeAplicable * 100).toInt()}% del valor del vehículo (${formatoMoneda(topePorLista)}).'
                            : '¡Atención! El total a solicitar (${formatoMoneda(totalASolicitar)}) supera el tope máximo de la línea de financiación (${formatoMoneda(topeFijo)}).',
                        style: const TextStyle(color: Color(0xFFD3141F), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              )
            else if (topeRealCalculado > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FFF0),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF2E7D32), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32), size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '¡Dentro del límite! Tenés un margen a favor de ${formatoMoneda(diferenciaFavor)} respecto al tope máximo (${formatoMoneda(topeRealCalculado)}).',
                        style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Saldo a Financiar:', style: TextStyle(fontSize: 13, color: Colors.black54)),
                Text(formatoMoneda(saldoAFinanciar), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Gastos Otorgamiento:', style: TextStyle(fontSize: 13, color: Colors.black54)),
                Text(formatoMoneda(gastosPrenda), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
              ],
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TOTAL SOLICITADO:', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  Text(formatoMoneda(totalASolicitar), style: const TextStyle(color: Color(0xFFD3141F), fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
            ),

            const SizedBox(height: 32),
            const Text("PROYECCIÓN DE CUOTAS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.black54, letterSpacing: 0.5)),
            const SizedBox(height: 12),

            Column(
              children: planSeleccionado.cuotas.map((cuota) {
                final valorCuota = totalASolicitar * (cuota['coeficiente'] / 1000);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${cuota['plazo']} Meses', style: const TextStyle(color: Color(0xFFD3141F), fontWeight: FontWeight.w800, fontSize: 13)),
                          Text('TNA: ${cuota['tna']}', style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(formatoMoneda(valorCuota), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}