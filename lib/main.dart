import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: NFCReaderScreen());
  }
}

class NFCReaderScreen extends StatefulWidget {
  @override
  _NFCReaderScreenState createState() => _NFCReaderScreenState();
}

class _NFCReaderScreenState extends State<NFCReaderScreen> {
  String _nfcData = "NFC未検出";

  Future<void> readNFC() async {
    setState(() {
      _nfcData = "読み取り中...";
    });

    try {
      // NFCタグを検出
      NFCTag tag = await FlutterNfcKit.poll();

      String displayData = 'ID: ${tag.id}\nType: ${tag.type}\n';

      // NDEFが利用可能かチェック
      if (tag.ndefAvailable == true) {
        // FlutterNfcKitのAPIでNDEFレコードを取得
        final ndefRecords = await FlutterNfcKit.readNDEFRecords();
        if (ndefRecords != null && ndefRecords.isNotEmpty) {
          for (var record in ndefRecords) {
            displayData += 'Record Type: ${record.type}\n';
            displayData += 'Payload: ${record.payload}\n';
          }
        } else {
          displayData += 'NDEFメッセージはありません';
        }
      } else {
        displayData += 'NDEF未対応タグ';
      }

      setState(() {
        _nfcData = displayData;
      });
    } catch (e) {
      setState(() {
        _nfcData = 'エラー: $e';
      });
    } finally {
      await FlutterNfcKit.finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('NFC Reader')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_nfcData),
              SizedBox(height: 20),
              ElevatedButton(onPressed: readNFC, child: Text('NFCを読み取る')),
            ],
          ),
        ),
      ),
    );
  }
}
