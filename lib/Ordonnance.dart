import 'package:flutter/material.dart';

class Ordonnance extends StatelessWidget {
  const Ordonnance({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(
      title: Text("Ordonnance Medicales"),
    centerTitle: true,
           ),
        body: Padding(padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const[
                Text("Ordonnance Securisee", style: TextStyle(fontSize:20, fontWeight: FontWeight.w300 ),),
                  Divider(),
            Text(" Patient : Germann Techi"),
            Text("Date : 20 septembre 2025"),
            SizedBox(height: 10),
            Text(" Médicaments :", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(""),
            Text(""),
            SizedBox(height: 10),
            Text(" Examens :", style: TextStyle(fontWeight: FontWeight.bold)),
            Text("• Analyse sanguine"),
            Text("• Radiographie thoracique"),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: Text("Dr.", textAlign: TextAlign.right),
            ),





          ]),



          )



        )));


        }

}

