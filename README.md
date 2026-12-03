# 🌿 Sue Plantas

Aplicativo mobile feito em **Flutter** para uma loja de plantas e artigos de jardinagem.
O foco é uma experiência de compra **limpa, rápida e responsiva**: funciona bem em celulares,
tablets, web e desktop, nos temas claro e escuro.

![Flutter](https://img.shields.io/badge/Flutter-3.22%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Material 3](https://img.shields.io/badge/Material-3-0C9869)
![Sem dependências externas](https://img.shields.io/badge/depend%C3%AAncias-0-success)

---

## ✨ Funcionalidades

### 🌗 Temas dark e light
- Segue o tema do sistema ao abrir o app.
- Botão para alternar entre claro e escuro em todas as telas, com animação.
- Paleta gerada a partir da cor da marca (`#0C9869`) com Material 3: todas as cores se ajustam sozinhas ao tema.

### 🛒 Sistema de compras
- Vitrine com **busca** (ignora acentos: “orquidea” encontra “Orquídea”) e **filtro por categoria**.
- Etiquetas de promoção com preço antigo riscado e percentual de desconto.
- Página do produto com seletor de quantidade.
- Carrinho com alteração de quantidade, **arrastar para remover** e botão **Desfazer**.
- Cálculo de subtotal, frete e total, com barra de progresso até o **frete grátis** (acima de R$ 150,00).
- Finalização com endereço de entrega e forma de pagamento (Pix, cartão ou boleto).
- Aba **Pedidos** com o histórico das compras e os detalhes de cada uma.

### 💬 Sistema de comentários
- Comentários com nome, data relativa (“hoje”, “há 3 dias”) e avatar.
- Botão **Útil** para marcar comentários de outras pessoas.
- Os comentários do próprio usuário aparecem com a etiqueta “Você” e podem ser excluídos.

### ⭐ Sistema de avaliações
- Nota de 1 a 5 estrelas, com validação no formulário.
- Média do produto, total de avaliações e **gráfico de distribuição** por estrelas.
- Nota média exibida nos cards da vitrine e na página do produto.

---

## 📱 Responsividade

O layout se adapta à largura da tela seguindo as classes de tamanho do Material 3:

| Largura | Dispositivo típico | Navegação | Layout |
|---|---|---|---|
| < 600 px | Celular | Barra inferior | Grade com 2 colunas, resumo do carrinho fixo embaixo |
| 600 – 839 px | Tablet em pé | Menu lateral | Grade com 3 colunas |
| 840 – 1199 px | Tablet deitado | Menu lateral | Produto e carrinho em duas colunas |
| ≥ 1200 px | Desktop / Web | Menu lateral expandido | Conteúdo centralizado com largura máxima |

Além disso:
- Os cards aumentam de altura quando o usuário aumenta o tamanho da fonte do sistema.
- Folhas inferiores (avaliação e checkout) sobem junto com o teclado.
- Áreas seguras (notch, barra de gestos) são respeitadas.

---

## 🧱 Estrutura do projeto

```
app_loja_de_plantas/
├── lib/
│   ├── main.dart                    # Ponto de entrada: temas e controladores
│   ├── core/
│   │   ├── theme.dart               # Temas claro e escuro (Material 3)
│   │   ├── responsive.dart          # Breakpoints e espaçamento lateral
│   │   └── formatters.dart          # Preço em R$, datas e plural
│   ├── models/                      # Product, Review, CartItem, Order
│   ├── data/
│   │   └── catalog.dart             # Produtos e avaliações de exemplo
│   ├── state/
│   │   ├── scope.dart               # Injeção de estado (context.watch / context.read)
│   │   ├── theme_controller.dart    # Tema atual
│   │   ├── cart_controller.dart     # Carrinho, frete e pedidos
│   │   └── review_controller.dart   # Avaliações e comentários
│   ├── screens/
│   │   ├── home_shell.dart          # Navegação adaptativa (barra inferior / menu lateral)
│   │   ├── shop_screen.dart         # Vitrine com busca e categorias
│   │   ├── product_details_screen.dart
│   │   ├── cart_screen.dart
│   │   └── orders_screen.dart
│   └── widgets/                     # Componentes reutilizáveis
│       ├── product_card.dart
│       ├── product_image.dart
│       ├── rating.dart              # Estrelas (exibição e seleção)
│       ├── reviews_section.dart     # Resumo de notas + lista de comentários
│       ├── review_form.dart         # Formulário de avaliação
│       ├── checkout_sheet.dart      # Finalização da compra
│       └── common.dart              # Botão de tema, badge do carrinho, etc.
└── test/
    ├── widget_test.dart             # Testes de interface
    └── controllers_test.dart        # Testes da lógica de compras e avaliações
```

### Gerenciamento de estado

O app não usa pacotes externos. O estado fica em classes `ChangeNotifier` (`CartController`,
`ReviewController`, `ThemeController`) disponibilizadas com um `InheritedNotifier` (`Scope`):

```dart
final cart = context.watch<CartController>();   // reconstrói o widget quando o carrinho muda
context.read<CartController>().add(produto);    // apenas executa uma ação
```

Se o projeto crescer, a troca para `provider` ou `riverpod` é direta, porque a API é parecida.

---

## 🚀 Como executar

### Pré-requisitos
- [Flutter](https://docs.flutter.dev/get-started/install) **3.22 ou superior** (Dart 3)
- Android Studio, Xcode ou Chrome para rodar o app

### Passo a passo

```bash
# 1. Clone o repositório
git clone <url-do-repositorio>
cd App-mobile-sue-plantas/app_loja_de_plantas

# 2. (Só na primeira vez) recrie as pastas de plataforma
#    As pastas android/ios/web/windows originais foram geradas com o Flutter 2
#    e não compilam nas versões atuais. Apague-as e gere novamente:
flutter create --platforms=android,ios,web,windows .

# 3. Instale as dependências
flutter pub get

# 4. Rode o app
flutter run                 # no emulador/celular conectado
flutter run -d chrome       # no navegador, ótimo para testar a responsividade
```

### Testes

```bash
flutter test
```

---

## 🗺️ Próximos passos

- [ ] Fotos reais dos produtos (basta trocar o ícone em `ProductImage` por `Image.asset`)
- [ ] Salvar carrinho, pedidos e tema no aparelho (`shared_preferences`)
- [ ] Back-end para produtos, avaliações e pagamentos (ex.: Firebase)
- [ ] Login de usuários
- [ ] Lista de favoritos

---

## 📄 Licença

Projeto acadêmico de uso livre para estudo.
