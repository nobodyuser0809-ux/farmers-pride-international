"use strict";
const fs=require("node:fs");
const path=require("node:path");
const file=path.join(process.cwd(),"android","app","src","main","AndroidManifest.xml");
if(!fs.existsSync(file))throw new Error("Capacitor AndroidManifest.xml was not generated.");
let xml=fs.readFileSync(file,"utf8");
const scheme="bw.co.farmersprideinternational.app";
if(!/<activity\\b/.test(xml))throw new Error("No Android activity found in manifest.");
xml=xml.replace(/<activity\\b([^>]*)>/,(tag,attrs)=>/android:launchMode=/.test(attrs)?tag.replace(/android:launchMode="[^"]*"/,'android:launchMode="singleTask"'):'<activity'+attrs+' android:launchMode="singleTask">');
if(!xml.includes('android:scheme="'+scheme+'"')){const filter='\\n            <intent-filter>\\n                <action android:name="android.intent.action.VIEW" />\\n                <category android:name="android.intent.category.DEFAULT" />\\n                <category android:name="android.intent.category.BROWSABLE" />\\n                <data android:scheme="'+scheme+'" android:host="auth-callback" />\\n            </intent-filter>\\n        ';xml=xml.replace('</activity>',filter+'</activity>');}
fs.writeFileSync(file,xml);console.log("Configured FPI auth callback: "+scheme+"://auth-callback");
