import 'dart:async';
import 'package:flutter/material.dart';
void main()=>runApp(const BakerApp());
const navy=Color(0xff142b4a), gold=Color(0xffc49a48);
const lessons={
 'Easy': [('Hello','مرحباً'),('Thank you','شكراً'),('Water','ماء'),('Good morning','صباح الخير'),('How are you?','كيف حالك؟')],
 'Medium':[('I would like some water','أريد بعض الماء'),('Where is the market?','أين السوق؟'),('I am learning Arabic','أنا أتعلم العربية')],
 'Hard':[('Practice makes progress','الممارسة تؤدي إلى التقدم'),('Could you explain this expression?','هل يمكنك شرح هذا التعبير؟')]
};
class BakerApp extends StatelessWidget{
 const BakerApp({super.key});
 @override Widget build(BuildContext c)=>MaterialApp(debugShowCheckedModeBanner:false,title:'Learn Arabic with Baker',theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:navy),useMaterial3:true),home:const Home());
}
class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_HomeState();}
class _HomeState extends State<Home>{
 int seconds=120; bool started=false; Timer? timer; bool arabic=true;
 final favorites=<String>{}; final passed=<String>{};
 final search=TextEditingController();
 @override void dispose(){timer?.cancel();search.dispose();super.dispose();}
 void start(){if(started||seconds==0)return;setState(()=>started=true);timer=Timer.periodic(const Duration(seconds:1),(t){if(seconds<=1){t.cancel();setState(()=>seconds=0);Navigator.of(context).popUntil((r)=>r.isFirst);showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('انتهت الفترة التجريبية'),content:const Text('هذه نهاية العرض التجريبي.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('حسناً'))]));}else{setState(()=>seconds--);}});}
 void open(Widget w){if(seconds>0)Navigator.push(context,MaterialPageRoute(builder:(_)=>w));}
 @override Widget build(BuildContext c){
 final words=lessons.values.expand((e)=>e).toList(); final q=search.text.toLowerCase();
 return Scaffold(appBar:AppBar(title:const Text('Learn Arabic with Baker'),backgroundColor:navy,foregroundColor:Colors.white),body:ListView(padding:const EdgeInsets.all(20),children:[
 Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(22)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('أهلاً بك في رحلة تعلّم اللغات',style:TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.bold)),const Text('One Payment. Lifetime Access.',style:TextStyle(color:gold)),const SizedBox(height:15),Text('الوقت التجريبي  ${seconds~/60}:${(seconds%60).toString().padLeft(2,'0')}',style:const TextStyle(color:Colors.white)),FilledButton(style:FilledButton.styleFrom(backgroundColor:gold),onPressed:seconds>0?start:null,child:Text(started?'بدأت التجربة':'ابدأ التجربة المجانية'))])),
 SwitchListTile(title:const Text('English → العربية'),value:arabic,onChanged:(v)=>setState(()=>arabic=v)),
 const Text('المستويات | Levels',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
 for(final e in lessons.entries)Card(child:ListTile(leading:const Icon(Icons.school,color:gold),title:Text(e.key),subtitle:Text('${e.value.length} كلمات تجريبية'),trailing:const Icon(Icons.chevron_right),onTap:()=>open(Lesson(name:e.key,words:e.value,arabic:arabic,favorites:favorites,passed:passed)))),
 const Text('القاموس | Dictionary',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
 TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'ابحث بالعربية أو الإنجليزية')),
 for(final w in words.where((w)=>w.$1.toLowerCase().contains(q)||w.$2.contains(q)))ListTile(title:Text(w.$1),subtitle:Text(w.$2),trailing:IconButton(icon:Icon(favorites.contains(w.$1)?Icons.star:Icons.star_border,color:gold),onPressed:()=>setState(()=>favorites.contains(w.$1)?favorites.remove(w.$1):favorites.add(w.$1)))),
 const Divider(),Text('المفضلة: ${favorites.join('، ')}'),Text('الدروس المجتازة: ${passed.join('، ')}'),
 const SizedBox(height:20),const Text('اكتشف الأردن | Discover Jordan',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
 for(final p in ['البتراء – Petra','البحر الميت – Dead Sea','العقبة – Aqaba','المدرج الروماني – Roman Theatre','جبل القلعة – Amman Citadel'])ListTile(leading:const Icon(Icons.landscape,color:gold),title:Text(p)),
 const Divider(),const Text('عرض تجريبي محلي فقط: لا يوجد تسجيل حساب أو دفع أو تفعيل حقيقي في هذه النسخة.')
 ]);}
}
class Lesson extends StatefulWidget{
 final String name;final List<(String,String)> words;final bool arabic;final Set<String> favorites,passed;
 const Lesson({super.key,required this.name,required this.words,required this.arabic,required this.favorites,required this.passed});
 @override State<Lesson> createState()=>_LessonState();
}
class _LessonState extends State<Lesson>{
 int index=0,correct=0;bool finished=false;
 @override Widget build(BuildContext c){final w=widget.words[index];final options=widget.words.map((e)=>widget.arabic?e.$2:e.$1).toList();return Scaffold(appBar:AppBar(title:Text(widget.name)),body:Padding(padding:const EdgeInsets.all(24),child:Column(children:[
 LinearProgressIndicator(value:(index+1)/widget.words.length),const SizedBox(height:35),
 Text(finished?'النتيجة: ${correct/widget.words.length*100}%':'اختر الترجمة الصحيحة',style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),
 if(finished)...[Text(correct/widget.words.length>=.8?'نجحت!':'حاول مرة أخرى'),FilledButton(onPressed:(){if(correct/widget.words.length>=.8)widget.passed.add(widget.name);Navigator.pop(context);},child:const Text('عودة')),if(correct/widget.words.length<.8)TextButton(onPressed:()=>setState((){index=0;correct=0;finished=false;}),child:const Text('إعادة الاختبار'))]
 else...[const SizedBox(height:20),Text(widget.arabic?w.$1:w.$2,style:const TextStyle(fontSize:32)),const SizedBox(height:20),for(final option in options)SizedBox(width:double.infinity,child:OutlinedButton(onPressed:()=>setState((){if(option==(widget.arabic?w.$2:w.$1))correct++;if(index==widget.words.length-1){finished=true;}else{index++;}}),child:Text(option,style:const TextStyle(fontSize:20))))],
 ])));}
}
