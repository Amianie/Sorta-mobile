import 'package:flutter/material.dart';

import 'core/sorta_theme.dart';
import 'view_models/app_view_model.dart';
import 'view_models/auth_view_model.dart';
import 'views/sorta_views.dart';

void main() => runApp(const SortaApp());

class SortaApp extends StatefulWidget {
  const SortaApp({super.key});

  @override
  State<SortaApp> createState() => _SortaAppState();
}

class _SortaAppState extends State<SortaApp> {
  late final AppViewModel _appViewModel;
  late final AuthViewModel _authViewModel;

  @override
  void initState() {
    super.initState();
    _appViewModel = AppViewModel();
    _authViewModel = AuthViewModel();
  }

  @override
  void dispose() {
    _appViewModel.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _appViewModel,
    builder: (context, _) => MaterialApp(
      title: 'Sorta',
      debugShowCheckedModeBanner: false,
      theme: buildSortaTheme(),
      home: _appViewModel.isAuthenticated
          ? AppShell(
              name: _appViewModel.name,
              email: _appViewModel.email,
              type: _appViewModel.accountType,
              tokens: _appViewModel.tokens,
              scans: _appViewModel.scans,
              posts: _appViewModel.posts,
              chats: _appViewModel.chats,
              onScan: _appViewModel.addConfirmedScan,
              onPost: _appViewModel.addWastePost,
              onChat: (name) => _appViewModel.openChat(name),
              onVerify: _appViewModel.verifyWastePost,
              onSendMessage: _appViewModel.sendMessage,
              onSignOut: _appViewModel.signOut,
            )
          : WelcomeScreen(
              authViewModel: _authViewModel,
              onContinue: _appViewModel.signIn,
            ),
    ),
  );
}
