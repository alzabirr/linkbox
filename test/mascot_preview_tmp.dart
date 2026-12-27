import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/app/theme/app_theme.dart';
import 'package:linkbox/app/theme/tokens.dart';
import 'package:linkbox/core/widgets/mascot.dart';
import 'package:linkbox/features/data/data_page.dart';
import 'package:linkbox/features/onboarding/onboarding_page.dart';
import 'package:linkbox/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'helpers/test_app.dart';

void main(){
 testWidgets('check artwork',(tester) async{
 await tester.binding.setSurfaceSize(const Size(390,844));
 for(final family in ['BricolageGrotesque','Outfit']){
 final loader=FontLoader(family)..addFont(rootBundle.load('assets/fonts/$family-Variable.ttf'));
 await loader.load();
 }
 final key=GlobalKey();
 Future<void> shot(String name) async {
 for(int i=0;i<5;i++){
 await tester.runAsync(()=>Future<void>.delayed(const Duration(milliseconds:70)));
 await tester.pump();
 }
 final image=await (key.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage();
 await tester.runAsync(()async{final data=await image.toByteData(format:ui.ImageByteFormat.png);File('build/clipi-$name.png').writeAsBytesSync(data!.buffer.asUint8List());});
 image.dispose();
 }
 final overrides=await testOverrides();
 Future<void> render(Widget child)async{
 await tester.pumpWidget(RepaintBoundary(key:key,child:ProviderScope(overrides:overrides,child:MaterialApp(debugShowCheckedModeBanner:false,theme:AppTheme.light(AppColors.primary),localizationsDelegates:AppLocalizations.localizationsDelegates,home:child))));
 await tester.pumpAndSettle();
 }
 await render(const DataPage());await shot('backup');
 await render(const OnboardingPage());await shot('welcome');
 await render(const Center(child:BlinkingMascot(size:220)));
 await tester.pump(const Duration(milliseconds:3900));await shot('blink');
 await render(Column(children:[for(final color in [AppColors.paper,AppColors.darkSurface]) Expanded(child:ColoredBox(color:color,child:Center(child:Wrap(spacing:12,runSpacing:16,children:[for(final m in MascotMood.values)Mascot(m,size:110)]))))]));
 await shot('mascots');
 });
}
