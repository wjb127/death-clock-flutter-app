# flutter_local_notifications 는 예약 내용을 Gson 으로 저장한다.
# R8 이 제네릭 정보를 지우면 예약과 재부팅 복원이 실패한다.
-keepattributes Signature, *Annotation*
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
