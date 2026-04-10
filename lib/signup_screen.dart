import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screen.dart';
import 'login_screen.dart';   // ⭐ ADD THIS

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool loading = false;

  Future<void> signup() async {

    if(nameController.text.isEmpty ||
       emailController.text.isEmpty ||
       passwordController.text.isEmpty ||
       confirmController.text.isEmpty){
      _error("Fill all fields");
      return;
    }

    if(passwordController.text != confirmController.text){
      _error("Passwords do not match");
      return;
    }

    try{

      setState(()=>loading=true);

      final cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      /// save profile to firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        'name':nameController.text.trim(),
        'email':emailController.text.trim(),
        'createdAt':FieldValue.serverTimestamp(),
      });

      if(!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder:(_)=>const MainNav()),
      );

    }catch(e){
      _error("Signup failed");
    }

    setState(()=>loading=false);
  }

  void _error(String msg){
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content:Text(msg)));
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      body: Container(
        width:double.infinity,
        height:double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors:[
              Color(0xFF6A5AE0),
              Color(0xFF8E7CFF),
              Color(0xFFF3F1FF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width:380,
              padding:const EdgeInsets.all(28),
              decoration:BoxDecoration(
                color:Colors.white,
                borderRadius:BorderRadius.circular(18),
                boxShadow:const[
                  BoxShadow(
                    color:Colors.black26,
                    blurRadius:18,
                    offset:Offset(0,10),
                  ),
                ],
              ),

              child:Column(
                crossAxisAlignment:CrossAxisAlignment.stretch,
                children:[

                  Image.asset('assets/foodx_logo.jpeg',height:100),

                  const SizedBox(height:16),

                  const Text("Create Account",
                    textAlign:TextAlign.center,
                    style:TextStyle(fontSize:22,fontWeight:FontWeight.bold),
                  ),

                  const SizedBox(height:24),

                  _input(nameController,"Full Name",Icons.person),
                  const SizedBox(height:16),

                  _input(emailController,"Email",Icons.email,
                      keyboardType:TextInputType.emailAddress),

                  const SizedBox(height:16),

                  _input(passwordController,"Password",Icons.lock,
                      isPassword:true),

                  const SizedBox(height:16),

                  _input(confirmController,"Confirm Password",
                      Icons.lock_outline,isPassword:true),

                  const SizedBox(height:24),

                  SizedBox(
                    height:48,
                    child:ElevatedButton(
                      style:ElevatedButton.styleFrom(
                        backgroundColor:const Color(0xFF6A5AE0),
                        shape:RoundedRectangleBorder(
                          borderRadius:BorderRadius.circular(10),
                        ),
                      ),
                      onPressed:loading?null:signup,
                      child:loading
                          ?const CircularProgressIndicator(color:Colors.white)
                          :const Text("Sign Up"),
                    ),
                  ),

                  const SizedBox(height:18),

                  /// ⭐ LOGIN OPTION ADDED HERE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      const Text("Already have an account? "),

                      GestureDetector(
                        onTap: (){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder:(_)=>const LoginScreen()),
                          );
                        },
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            color: Color(0xFF6A5AE0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                    ],
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _input(
      TextEditingController controller,
      String hint,
      IconData icon,
      {bool isPassword=false,
        TextInputType keyboardType=TextInputType.text}){

    return TextField(
      controller:controller,
      obscureText:isPassword,
      keyboardType:keyboardType,
      decoration:InputDecoration(
        hintText:hint,
        prefixIcon:Icon(icon),
        border:OutlineInputBorder(
          borderRadius:BorderRadius.circular(10),
        ),
      ),
    );
  }
}