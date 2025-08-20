# Checklist de Veículos

O **Checklist de Veículos** é uma solução completa e multiplataforma, desenvolvida em Flutter e integrada com o Firebase, projetada para digitalizar e otimizar o processo de inspeção de frotas.

Isto permite que as inspeções sejam realizadas de forma rápida por motoristas, enquanto gestores têm acesso a um painel administrativo completo para gerir dados e gerar relatórios.

---

## Como Funciona

O processo é simples e robusto, dividido em duas experiências principais, baseadas no perfil do utilizador:

1.  **Autenticação Segura:** O processo começa com um login seguro, utilizando contas Google ou e-mail e senha, gerido pelo Firebase Authentication.
2.  **Direcionamento por Perfil:** Após o login, o sistema verifica no Firestore se o utilizador é `admin` ou `user` e exibe o painel correspondente.
3.  **Realização do Checklist:** O colaborador seleciona um veículo e preenche o formulário de inspeção item por item, submetendo os dados para o Firestore no final.
4.  **Gestão e Análise:** O administrador tem acesso total aos dados para gerir cadastros, acompanhar problemas através de notificações e gerar relatórios detalhados.

---

## Funcionalidades Principais

O projeto está organizado com funcionalidades específicas para cada tipo de utilizador:

-   **Para Colaboradores:**
    -   **Dashboard de Utilizador:** Acesso rápido para iniciar um novo checklist.
    -   **Checklist Guiado:** Interface passo a passo para marcar itens como "OK" ou com "Problema", com a possibilidade de adicionar notas.
    -   **Histórico de Submissões:** Consulta de todos os checklists já realizados.
-   **Para Administradores:**
    -   **Painel de Controlo:** Acesso a todas as ferramentas de gestão.
    -   **Gestão de Utilizadores, Veículos e Itens:** Ferramentas para adicionar, editar ou remover cadastros.
    -   **Central de Notificações:** Área para visualizar checklists com problemas pendentes de revisão.
    -   **Relatórios em PDF:** Ferramenta para filtrar submissões e exportar relatórios detalhados.

---

## Armazenamento de Dados

Todas as informações são armazenadas no **Firestore**, a base de dados da Google (Firebase). Cada coleção tem uma estrutura bem definida:

-   `users`: Guarda os dados dos utilizadores, incluindo o seu `role` (cargo).
-   `vehicles`: Contém la lista de veículos disponíveis para inspeção.
-   `checklistItems`: Armazena todos os itens que fazem parte do checklist.
-   `checklistSubmissions`: Guarda cada checklist preenchido, associando utilizador, veículo e as respostas de cada item.

---

## Como Executar no seu PC (Ambiente Local)

Para executar este projeto na sua máquina, siga os passos abaixo.

### Pré-requisitos:

-   **Flutter SDK** instalado.
-   Um editor de código como **VS Code** ou **Android Studio**.
-   Um projeto ativo no **Firebase**.

### Passo a Passo:

1.  **Copie o Projeto:**
    Faça o download do código ou, se tiver o Git instalado, clone o repositório para a sua máquina.

2.  **Instale as Dependências:**
    Abra o terminal na pasta do projeto e execute:
    ```bash
    flutter pub get
    ```

3.  **Configure o Firebase:**
    -   Siga o guia oficial do FlutterFire para ligar o seu projeto Firebase a esta aplicação: [**Documentação do FlutterFire**](https://firebase.flutter.dev/docs/cli/).
    -   Normalmente, isto envolve executar `flutterfire configure` e seguir os passos indicados.

4.  **Configure as Credenciais de Autenticação:**
    -   Este projeto utiliza um ficheiro para gerir os serviços de autenticação. Na pasta `lib/services/`, vais encontrar o ficheiro `MODIFICAR_auth_service.dart`.
    -   **Primeiro, renomeie este ficheiro para `auth_service.dart`**.
    -   Depois, abra o ficheiro e insira o seu **Client ID do Google Sign-In para a web**, que pode ser obtido na consola da Google Cloud:
        ```dart
        // lib/services/auth_service.dart

        GoogleSignIn get _googleSignIn {
          if (kIsWeb) {
            return GoogleSignIn(
              // COLOQUE O SEU CLIENT ID PARA A WEB AQUI
              clientId: 'SEU_CLIENT_ID_AQUI.apps.googleusercontent.com',
            );
          }
          return GoogleSignIn();
        }
        ```
    -   **Importante:** Este passo é crucial para que o login com o Google funcione corretamente.

5.  **Execute o Programa:**
    Com tudo configurado, basta conectar um dispositivo ou iniciar um emulador e executar:
    ```bash
    flutter run
    ```
    A partir daí, a aplicação será compilada e executada no seu ambiente de desenvolvimento.