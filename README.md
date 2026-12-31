# uniqlo_wake_up
Absolutely no AI used! 

this is a rebuild of the uniqlo wake up in flutter. My goal is to make it 
as close as possible to the original, but with a few enhancements. It uses the 
system alarm API, which means that we are basically setting an alarm as per the 
built-in clock app (and thusly will appear there). The original app presumably 
did not have alarm access, which is why it had to be left open when the app was closed.
How it worked beyond that is a little bit of a mystery. I'm not sure a plist or androidmanifest
perm exists now that would allow one to be able to play audio purely by the fact that the screen was 
locked whilst the app was the last one open. It also has options for location perm or not.

There are a few logistical challenges that using the alarm api introduces.
1. We need to assemble the audio before we callout to set the alarm. This is a problem because it means recurring alarms 
    need to have the app opened at some point to build the next ones. An option is every time the app is open, look ahead at what alarms we need to set, and then try to set those based on some saved structure and comparison against what the system has (if we can query that). Another option is to figure out a way we can update the audio, and set them as recurring in the system. This will need to be very robust, since we can't not set an alarm. Need to explain to the user what happened if an alarm failed.
2. How do we keep track of what alarms exist and were set by this app, and what other alarms are not related to this app? I think we
    need to save the users alarms in JSON, and use that to capture state of the alarm. 

TODOs:
1. Alarm handling and setting
2. Finish alarm page.
3. Do world map page
4. settings page
5. animations for vectors when alarm is going off
6. Alarm stopping functionality
7. Fix some of the broken svgs from bad export
8. fix some of the music tracks in FFMPEG (Rainy and Sunny are done)
9. Clean up welcome screen (there exists one with a cool vector, find images)
10. Handle unknown weather better and clean up weather codes.

