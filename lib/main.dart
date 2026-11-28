import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: const Color.fromARGB(255, 129, 136, 63))),
      home: const MyHomePage(title: 'Calculadora'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  //mostrar lo que pulsamos en los botones
  void borrarTodo() {
    setState(() {
      pantalla = '';
      operacionAnterior = '';
    });
  }
  void borrarEntrada() {
    if (operacionAnterior.isNotEmpty || pantalla == 'Error') {
      borrarTodo();
      return;
    }

    setState(() {
      // Quita el número del final, incluida su parte decimal.
      pantalla = pantalla.replaceFirst(RegExp(r'[0-9.,]+$'), '');

      // Si estábamos escribiendo un único número negativo, quita también el signo.
      if (pantalla == '-') pantalla = '';
    });
  }
  void borrarCaracter() {
    if (pantalla == 'Error') {
      borrarTodo();
      return;
    }

    if (pantalla.isEmpty) return;

    setState(() {
      pantalla = pantalla.substring(0, pantalla.length - 1);
      operacionAnterior = '';
    });
  }
  String pantalla = '';
  String operacionAnterior = '';
  void escribirNumero(String numero) {
    final esOperador = ['+', '-', '*', '/'].contains(numero);

    setState(() {
      if (pantalla == 'Error' || (operacionAnterior.isNotEmpty && !esOperador)) {
        pantalla = '';
      }

      operacionAnterior = '';
      pantalla += numero;
    });
  }

  void calcular() {
    final operacion = pantalla.trim()
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll(',', '.');

    if (operacion.isEmpty) return;

    String resultado;

    try {
      final expresion = GrammarParser().parse(operacion);
      final valor = RealEvaluator(ContextModel()).evaluate(expresion);

      resultado = valor.isFinite
          ? valor.toString().replaceFirst(RegExp(r'\.0$'), '')
          : 'Error';
    } on FormatException {
      resultado = 'Error';
    } on ArgumentError {
      resultado = 'Error';
  }
  

  setState(() {
    operacionAnterior = '$pantalla =';
    pantalla = resultado;
  });
}

  

  @override
  Widget build(BuildContext context) {
    final partes = pantalla.split(RegExp(r'[+*/-]'));
    final textoSuperior = (operacionAnterior.isNotEmpty
            ? operacionAnterior
            : pantalla)
        .replaceAll('*', ' × ')
        .replaceAll('/', ' ÷ ')
        .replaceAll('+', ' + ')
        .replaceAll('-', ' − ')
        .trim();

    final textoInferior = operacionAnterior.isNotEmpty
        ? pantalla
        : partes.lastWhere((parte) => parte.isNotEmpty, orElse: () => '0');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF14282B),
        foregroundColor: const Color(0xFFE8C887),
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                  image: const DecorationImage(image: AssetImage('assets/images/fondo_visor.jpg'),
                  fit: BoxFit.cover,
                  alignment: Alignment.centerLeft,
                ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      textoSuperior,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 18, color: (Colors.amber),
                      )
                    ),
                    const SizedBox(height: 4),
                    Text(
                      textoInferior,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 36, color: (Colors.amber)),
                    )
                  ],
                ),
              ),
            ),
            
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/fondo_teclado.jpg'),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: (){
                            pantalla = '($pantalla)/100';
                            calcular();
                          },
                          child: const Text('%'),
                          ),
                        ),              
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: borrarEntrada,
                          child: const Text('CE'),
                          ),
                        ),              
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: borrarTodo,
                          child: const Text('C'),
                          ),
                        ),              
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: borrarCaracter,
                          child: Icon(Icons.backspace_outlined),
                          ),
                        ),              
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: (){
                              pantalla = 'sqrt($pantalla)';
                              calcular();
                            },
                          child: const Text('²√x'),
                          ), 
                        ),             
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: (){
                              pantalla = '($pantalla)^2';
                              calcular();
                            },
                          child: Icon(Icons.superscript),
                          ),
                        ),              
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: (){
                              pantalla = '1/($pantalla)';
                              calcular();
                            },
                          child: const Text('1/X'),
                          ),
                        ),              
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: () => escribirNumero('÷'),
                          child: const Text('÷'),
                          ), 
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: () => escribirNumero('7'),
                          child: const Text('7'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: () => escribirNumero('8'),
                          child: const Text('8'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: () => escribirNumero('9'),
                          child: const Text('9'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: () => escribirNumero('*'),
                          child: Icon(Icons.close),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: () => escribirNumero('4'),
                          child: const Text('4'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                          onPressed: () => escribirNumero('5'),
                          child: const Text('5'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: () => escribirNumero('6'),
                            child: const Text('6'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: () => escribirNumero('-'),
                            child: Icon(Icons.remove),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: () => escribirNumero('1'),
                            child: const Text('1'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: () => escribirNumero('2'),
                            child: const Text('2'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(3),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: () => escribirNumero('3'),
                            child: const Text('3'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(2),
                          child: 
                          FloatingActionButton(
                            backgroundColor: const Color(0xF0202528),
                            foregroundColor: Colors.amber,
                            elevation: 3,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(40)
                            ),
                            onPressed: () => escribirNumero('+'),
                            child: Icon(Icons.add),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Padding(padding: const EdgeInsets.all(2),
                        child: 
                        FloatingActionButton(
                          backgroundColor: const Color(0xF0202528),
                          foregroundColor: Colors.amber,
                          elevation: 3,
                          shape: RoundedSuperellipseBorder(
                            borderRadius: BorderRadius.circular(40)
                          ),
                          onPressed: () {
                            if (pantalla.isEmpty || pantalla == 'Error') return;
        
                            pantalla = '($pantalla) * (-1)';
                            calcular();
                          },
                          child: const Text('±'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(padding: const EdgeInsets.all(2),
                        child: 
                        FloatingActionButton(
                          backgroundColor: const Color(0xF0202528),
                          foregroundColor: Colors.amber,
                          elevation: 3,
                          shape: RoundedSuperellipseBorder(
                            borderRadius: BorderRadius.circular(40)
                          ),
                          onPressed: () => escribirNumero('0'),
                          child: const Text('0'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(padding: const EdgeInsets.all(2),
                        child: 
                        FloatingActionButton(
                          backgroundColor: const Color(0xF0202528),
                          foregroundColor: Colors.amber,
                          elevation: 3,
                          shape: RoundedSuperellipseBorder(
                            borderRadius: BorderRadiusGeometry.circular(2000)
                          ),
                          onPressed: () => escribirNumero(','),
                          child: const Text(','),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(padding: const EdgeInsets.all(2),
                        child: 
                        FloatingActionButton(
                          backgroundColor: const Color(0xF0202528),
                          foregroundColor: Colors.amber,
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(40)
                          ),
                          onPressed: calcular,
                          child: Icon(Icons.drag_handle),
                        ),
                      ),
                    ),
              ],
            ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
