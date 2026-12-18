# Room creates WorkManager's generated database through reflection.
-keep class androidx.work.impl.WorkDatabase
-keep class androidx.work.impl.WorkDatabase_Impl {
    <init>();
}