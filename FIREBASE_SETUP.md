# Configuração do Firebase

## ⚠️ IMPORTANTE - Arquivos Sensíveis

Este projeto usa Firebase e contém arquivos de configuração sensíveis que **NÃO devem ser commitados** no GitHub:

### Arquivos que você precisa configurar localmente:

1. **`android/app/google-services.json`**
   - Use o arquivo `android/app/google-services.example.json` como base
   - Baixe o arquivo real do Firebase Console
   - Substitua os placeholders pelos valores reais

2. **`lib/firebase_options.dart`**
   - Use o arquivo `lib/firebase_options.example.dart` como base
   - Execute `flutterfire configure` para gerar automaticamente
   - Ou substitua manualmente os placeholders pelos valores reais

### Como configurar:

1. **Instale o FlutterFire CLI:**
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. **Configure o Firebase:**
   ```bash
   flutterfire configure
   ```

3. **Ou configure manualmente:**
   - Copie `firebase_options.example.dart` para `firebase_options.dart`
   - Copie `google-services.example.json` para `google-services.json`
   - Substitua todos os placeholders pelos valores reais do seu projeto Firebase

### Valores que você precisa substituir:

- `YOUR_PROJECT_ID`: ID do seu projeto Firebase
- `YOUR_PROJECT_NUMBER`: Número do projeto Firebase
- `YOUR_API_KEY`: Chave da API para cada plataforma
- `YOUR_APP_ID`: ID do app para cada plataforma
- `YOUR_MESSAGING_SENDER_ID`: ID do remetente de mensagens
- `YOUR_MEASUREMENT_ID`: ID de medição (Analytics)

### Segurança:

- ✅ Os arquivos sensíveis estão no `.gitignore`
- ✅ Arquivos de exemplo foram criados
- ⚠️ **NUNCA** commite arquivos com chaves reais
- ⚠️ **SEMPRE** verifique o `.gitignore` antes de fazer push

## Como executar o projeto:

1. Clone o repositório
2. Configure os arquivos do Firebase (veja acima)
3. Execute `flutter pub get`
4. Execute `flutter run`