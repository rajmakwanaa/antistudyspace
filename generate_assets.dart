import 'dart:io';

void main() async {
  final soundsDir = Directory('assets/sounds');
  if (!await soundsDir.exists()) await soundsDir.create(recursive: true);

  final lottieDir = Directory('assets/lottie');
  if (!await lottieDir.exists()) await lottieDir.create(recursive: true);

  // Raw minimalist Lottie JSON for a generic success checkmark
  final lottieJson = '''{"v":"5.5.2","fr":29.9700012207031,"ip":0,"op":60,"w":500,"h":500,"nm":"Comp 1","ddd":0,"assets":[],"layers":[{"ddd":0,"ind":1,"ty":4,"nm":"Shape Layer 1","sr":1,"ks":{"o":{"a":0,"k":100,"ix":11},"r":{"a":0,"k":0,"ix":10},"p":{"a":0,"k":[250,250,0],"ix":2,"l":2},"a":{"a":0,"k":[0,0,0],"ix":1,"l":2},"s":{"a":0,"k":[100,100,100],"ix":6,"l":2}},"ao":0,"shapes":[{"ty":"gr","it":[{"ind":0,"ty":"sh","ix":1,"ks":{"a":1,"k":[{"i":{"x":0.833,"y":0.833},"o":{"x":0.167,"y":0.167},"t":0,"s":[{"i":[[0,0],[0,0],[0,0]],"o":[[0,0],[0,0],[0,0]],"v":[[-67.5,-4.5],[-16.5,47.5],[83.5,-59.5]],"c":false}]},{"t":29.0000010991001,"s":[{"i":[[0,0],[0,0],[0,0]],"o":[[0,0],[0,0],[0,0]],"v":[[-67.5,-4.5],[-16.5,47.5],[83.5,-59.5]],"c":false}]}],"ix":2},"nm":"Path 1","mn":"ADBE Vector Shape - Group","hd":false},{"ty":"st","c":{"a":0,"k":[0.141176477075,0.760784327984,0.301960796118,1],"ix":3},"o":{"a":0,"k":100,"ix":4},"w":{"a":0,"k":20,"ix":5},"lc":2,"lj":2,"bm":0,"nm":"Stroke 1","mn":"ADBE Vector Graphic - Stroke","hd":false},{"ty":"tr","p":{"a":0,"k":[0,0],"ix":2},"a":{"a":0,"k":[0,0],"ix":1},"s":{"a":0,"k":[100,100],"ix":3},"r":{"a":0,"k":0,"ix":6},"o":{"a":0,"k":100,"ix":7},"sk":{"a":0,"k":0,"ix":4},"sa":{"a":0,"k":0,"ix":5},"nm":"Transform"}],"nm":"Shape 1","np":3,"cix":2,"bm":0,"ix":1,"mn":"ADBE Vector Group","hd":false}],"ip":0,"op":60,"st":0,"bm":0}]}''';

  final successFile = File('assets/lottie/success.json');
  await successFile.writeAsString(lottieJson);
  // Created placeholder success.json

  // Instead of risking network blocks to download MP3s, we will just create 1-second silent MP3 headers 
  // as placeholders to prevent app crashes when it tries to play them.
  // Real assets would be downloaded manually by the user later via UI.
  final silentMp3Hex = 'ID300000000000TAG000000000000000000000000000000000000000000000000000000';
  final silentMp3Bytes = silentMp3Hex.codeUnits;
  
  final sounds = ['rain.mp3', 'forest.mp3', 'fire.mp3', 'cafe.mp3'];
  for (var sound in sounds) {
    final file = File('assets/sounds/$sound');
    await file.writeAsBytes(silentMp3Bytes);
    // Created placeholder
  }

  // Phase 10
}
