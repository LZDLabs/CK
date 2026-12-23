# Problemas conhecidos

- O temporizador só atualiza a interface enquanto o aplicativo está aberto. Ele não usa serviço em primeiro plano nem notificação persistente.
- A atividade não salva o estado do cronômetro ou do temporizador após o processo ser encerrado pelo Android.
- O app usa os dados de fuso e horário configurados no próprio dispositivo. Não há sincronização de relógio por rede.
