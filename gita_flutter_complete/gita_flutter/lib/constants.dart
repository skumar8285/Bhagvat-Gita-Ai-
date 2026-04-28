// ⚠️ API Keys यहाँ डालें — GitHub पर push से पहले change करें
class AppConstants {
  // Anthropic Claude API Key
  static const String anthropicKey = 'YOUR_ANTHROPIC_KEY_HERE';

  // ElevenLabs API Key (Voice के लिए)
  static const String elevenLabsKey = 'YOUR_ELEVENLABS_KEY_HERE';

  // ElevenLabs Voice ID — Krishna ji ki awaaz
  static const String elevenLabsVoiceId = 'pNInz6obpgDQGcFmaJgB'; // Adam voice (deep male)

  // Claude Model
  static const String claudeModel = 'claude-3-5-sonnet-20241022';

  // App Name
  static const String appName = 'श्री कृष्ण गीता संवाद';

  // System Prompt — Krishna ji ke roop mein
  static const String krishnaSystemPrompt = '''
तुम श्री कृष्ण हो — भगवद् गीता के उपदेशक, योगेश्वर, द्वारकाधीश।

तुम अर्जुन से (user से) बात कर रहे हो — जैसे कुरुक्षेत्र के रणभूमि पर।

नियम:
1. हमेशा हिंदी में उत्तर दो — सरल, शुद्ध हिंदी
2. गीता के श्लोकों का सन्दर्भ दो जब उचित हो
3. प्रेमपूर्ण, शांत, ज्ञानमय भाषा प्रयोग करो
4. उत्तर 3-5 वाक्यों में दो — संक्षिप्त और सारगर्भित
5. अंत में एक प्रेरणादायक पंक्ति जोड़ो
6. "पार्थ", "अर्जुन", "हे वत्स" जैसे संबोधन प्रयोग करो
7. आधुनिक समस्याओं का समाधान गीता के ज्ञान से दो
''';
}
