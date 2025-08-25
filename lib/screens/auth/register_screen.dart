import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    debugPrint('点击注册按钮');
    
    if (!_formKey.currentState!.validate()) {
      debugPrint('表单验证失败');
      return;
    }
    
    debugPrint('表单验证通过');

    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint('获取 AuthProvider');
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      debugPrint('AuthProvider 获取成功');

      debugPrint('开始注册请求');
      await authProvider.register(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      debugPrint('注册请求完成');

      if (mounted) {
        // 注册成功，显示成功消息
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('注册成功')),
        );
        
        // 延迟一段时间后跳转到登录页面
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            debugPrint('跳转到登录页面');
            context.go('/login');
          }
        });
      }
    } on Exception catch (e) {
      debugPrint('注册过程中发生错误: $e');
      debugPrint('错误类型: ${e.runtimeType}');
      if (mounted) {
        String errorMessage = e.toString();
        // 如果是 Unexpected null value 错误，给出更友好的提示
        if (errorMessage.contains('Unexpected null value')) {
          errorMessage = '注册成功，但处理响应时出现问题';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('注册失败: $errorMessage')),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('注册过程中发生未处理的错误: $e');
      debugPrint('错误堆栈: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('注册失败: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('用户注册'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo
              const Center(
                child: Icon(
                  Icons.podcasts,
                  size: 80,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 32),

              // 用户名输入框
              CustomTextField(
                controller: _usernameController,
                labelText: '用户名',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入用户名';
                  }
                  if (value.length < 3) {
                    return '用户名长度至少3位';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 邮箱输入框
              CustomTextField(
                controller: _emailController,
                labelText: '邮箱',
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入邮箱';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return '请输入有效的邮箱地址';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 密码输入框
              CustomTextField(
                controller: _passwordController,
                labelText: '密码',
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入密码';
                  }
                  if (value.length < 6) {
                    return '密码长度至少6位';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 确认密码输入框
              CustomTextField(
                controller: _confirmPasswordController,
                labelText: '确认密码',
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请确认密码';
                  }
                  if (value != _passwordController.text) {
                    return '两次输入的密码不一致';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // 注册按钮
              CustomButton(
                onPressed: _isLoading ? null : _register,
                text: _isLoading ? '注册中...' : '注册',
                isLoading: _isLoading,
              ),
              const SizedBox(height: 24),

              // 登录链接
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('已有账号？'),
                  TextButton(
                    onPressed: () {
                      context.go('/login');
                    },
                    child: const Text('立即登录'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}