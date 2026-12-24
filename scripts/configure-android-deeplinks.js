"use strict";
const fs=require("node:fs");
const path=require("node:path");
const file=path.join(process.cwd(),"android","app","src","main","AndroidManifest.xml");
if(!fs.existsSync(file))throw new Error("Capacitor AndroidManifest.xml was not generated.");
let xml=fs.readFileSync(file,"utf8");
const scheme="bw.co.farmersprideinternational.app";
const activity=xml.match(/<activity\b[^>]*>/);
if(!activity)throw new Error("No Android activity found in manifest.");
const activityTag=activity[0];
const updatedTag=/android:launchMode=/.test(activityTag)?activityTag.replace(/android:launchMode="[^"]*"/,'android:launchMode="singleTask"'):activityTag.replace(/>$/,' android:launchMode="singleTask">');
xml=xml.replace(activityTag,updatedTag);
if(!xml.includes('android:scheme="'+scheme+'"')){
  const filter=[
    "            <intent-filter>",
    '                <action android:name="android.intent.action.VIEW" />',
    '                <category android:name="android.intent.category.DEFAULT" />',
    '                <category android:name="android.intent.category.BROWSABLE" />',
    '                <data android:scheme="'+scheme+'" android:host="auth-callback" />',
    "            </intent-filter>"
  ].join("\n");
  xml=xml.replace("</activity>",filter+"\n        </activity>");
}
fs.writeFileSync(file,xml);
console.log("Configured FPI auth callback: "+scheme+"://auth-callback");
