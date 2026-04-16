import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/login_with_gov_use_case.dart";
import "package:prototype_health_center/shell/main_shell.dart";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  var _enviando = false;

  Future<void> _entrarComGov() async {
    setState(() => _enviando = true);
    await context.read<LoginWithGovUseCase>()();
    if (!mounted) return;

    setState(() => _enviando = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              cs.primaryContainer.withValues(alpha: 0.45),
              cs.surfaceContainerLowest,
              cs.surfaceContainerLowest,
            ],
            stops: const [0.0, 0.42, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Spacer(flex: 2),
                Icon(Icons.local_hospital_rounded, size: 72, color: cs.primary),
                const SizedBox(height: 28),
                Text(
                  "SaúdeFácil",
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                    color: cs.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  "Parnaíba · Rede municipal de saúde",
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Como deseja entrar",
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.25,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Escolha uma forma de acesso. Novas opções podem ser "
                        "incluídas conforme a prefeitura disponibilizar.",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.45,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: _enviando ? null : _entrarComGov,
                        icon: _enviando
                            ? const SizedBox.shrink()
                            : Icon(
                                Icons.verified_user_rounded,
                                size: 22,
                                color: cs.onPrimary,
                              ),
                        label: _enviando
                            ? SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: cs.onPrimary,
                                ),
                              )
                            : const Text("Entrar com gov.br"),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      // const SizedBox(height: 12),
                      // OutlinedButton(
                      //   onPressed: null,
                      //   style: OutlinedButton.styleFrom(
                      //     padding: const EdgeInsets.symmetric(
                      //       vertical: 14,
                      //       horizontal: 16,
                      //     ),
                      //     shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(14),
                      //     ),
                      //     disabledForegroundColor: cs.onSurfaceVariant
                      //         .withValues(alpha: 0.65),
                      //     side: BorderSide(
                      //       color: cs.outlineVariant.withValues(alpha: 0.65),
                      //     ),
                      //   ),
                      //   child: Row(
                      //     children: [
                      //       Icon(
                      //         Icons.badge_outlined,
                      //         size: 22,
                      //         color: cs.onSurfaceVariant.withValues(alpha: 0.55),
                      //       ),
                      //       const SizedBox(width: 12),
                      //       Expanded(
                      //         child: Column(
                      //           crossAxisAlignment: CrossAxisAlignment.start,
                      //           children: [
                      //             Text(
                      //               "Número do Cartão do SUS",
                      //               style: theme.textTheme.titleSmall?.copyWith(
                      //                 fontWeight: FontWeight.w600,
                      //                 color: cs.onSurfaceVariant.withValues(
                      //                   alpha: 0.75,
                      //                 ),
                      //               ),
                      //             ),
                      //             const SizedBox(height: 2),
                      //             Text(
                      //               "Em breve",
                      //               style: theme.textTheme.labelMedium
                      //                   ?.copyWith(
                      //                 color: cs.onSurfaceVariant.withValues(
                      //                   alpha: 0.55,
                      //                 ),
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
