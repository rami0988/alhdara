import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'cubit.dart';
import 'states.dart';

class QrScannerView extends StatelessWidget {
  const QrScannerView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QrScanCubit(),
      child: const QrScannerBody(),
    );
  }
}

class QrScannerBody extends StatefulWidget {
  const QrScannerBody({super.key});

  @override
  State<QrScannerBody> createState() => _QrScannerBodyState();
}

class _QrScannerBodyState extends State<QrScannerBody> {
  bool _isScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("QR Scanner")),
      body: BlocBuilder<QrScanCubit, QrScanState>(
        builder: (context, state) {
          return Column(
            children: [
              Expanded(
                flex: 3,
                child: MobileScanner(
                  onDetect: (capture) {
                    if (_isScanned) return;
                    final barcode = capture.barcodes.first;
                    final String? raw = barcode.rawValue;
                    if (raw != null) {
                      _isScanned = true;
                      context.read<QrScanCubit>().parseScannedData(raw);
                    }
                  },
                ),
              ),
              Expanded(
                flex: 2,
                child: _buildScanResult(state),
              ),
              if (_isScanned)
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isScanned = false;
                    });
                    context.read<QrScanCubit>().reset();
                  },
                  child: const Text("Scan Again"),
                )
            ],
          );
        },
      ),
    );
  }

  Widget _buildScanResult(QrScanState state) {
    if (state is QrInitial) {
      return const Center(child: Text("Scan a QR code"));
    } else if (state is QrScanSuccess) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Personnel: ${state.data['personnel']?.join(', ') ?? 'N/A'}"),
          Text("Note: ${state.data['note'] ?? 'N/A'}"),
        ],
      );
    } else if (state is QrScanError) {
      return Center(
        child: Text(state.message, style: const TextStyle(color: Colors.red)),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}
