import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: MyHome());
  }
}

List<bool> pressed = [
  false,
  false,
  false,
  false,
  false,
  false,
  false,
  false,
  false,
];

class MyHome extends StatefulWidget {
  const MyHome({super.key});

  @override
  State<MyHome> createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  String _nfcData = "スタンプ未獲得";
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
        if (ndefRecords.isNotEmpty) {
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
      Future.delayed(Duration(seconds: 5), () {
        setState(() {
          int ran = Random().nextInt(9);
          pressed[ran] = true;
          print(ran);
        });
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
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("スタンプラリー"),
            StampWidget(),
            ElevatedButton(onPressed: readNFC, child: Text("スタンプを押してもらう")),
          ],
        ),
      ),
    );
  }
}

class StampWidget extends StatefulWidget {
  const StampWidget({super.key});

  @override
  State<StampWidget> createState() => _StampWidgetState();
}

class _StampWidgetState extends State<StampWidget> {
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    double margin = 10;
    double ContainerSize = (size.width - margin) / 3;

    Widget Stamp(int num) {
      return num == 0
          ? Container(
              width: ContainerSize,
              height: ContainerSize,
              decoration: BoxDecoration(
                border: Border.all(),
                color: const Color.fromARGB(255, 88, 161, 221),
              ),
              alignment: Alignment.center,
              child: Text(
                "?",
                style: TextStyle(fontSize: 70),
                textAlign: TextAlign.center,
              ),
            )
          : Container(
              width: ContainerSize,
              height: ContainerSize,
              child: Image.asset("assets/images/$num.jpg"),
            );
    }

    return Container(
      color: Colors.blue,
      width: size.width - margin,
      height: size.width - margin,
      child: Column(
        children: [
          Row(
            children: [
              Stamp(pressed[0] ? 1 : 0),
              Stamp(pressed[1] ? 2 : 0),
              Stamp(pressed[2] ? 3 : 0),
            ],
          ),
          Row(
            children: [
              Stamp(pressed[3] ? 4 : 0),
              Stamp(pressed[4] ? 5 : 0),
              Stamp(pressed[5] ? 6 : 0),
            ],
          ),
          Row(
            children: [
              Stamp(pressed[6] ? 7 : 0),
              Stamp(pressed[7] ? 8 : 0),
              Stamp(pressed[8] ? 9 : 0),
            ],
          ),
        ],
      ),
    );
  }
}
