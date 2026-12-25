// Original temporary score for Black Bloom. Offline stereo render, 32 kHz.
// Run from a scratch directory containing music, ambience and sfx folders.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <random>
#include <string>
#include <vector>
using namespace std;
constexpr int R=32000;
constexpr double T=6.283185307179586;
mt19937 rng(12718);
double u(){return double(rng())/rng.max();}
double nz(){return 2*u()-1;}
double hz(double k){return 440*exp2((k-69)/12);}
double sat(double x){return clamp(x,0.,1.);}
double ramp(double x){x=sat(x);return x*x*(3-2*x);}
struct Frame{float l=0,r=0;};
struct Track{
 int n; vector<Frame> a;
 Track(double seconds):n(lround(seconds*R)),a(n){}
 void put(int i,double v,double pan){
    auto &s=a[(i+n)%n];s.l+=v*sqrt(1-pan);s.r+=v*sqrt(1+pan);
 }
 // Circular filtered reflections preserve the tails across the loop boundary.
 void room(double wet,double decay,bool loop=true){
    for(int k=0;k<14;k++){
       int d=int((.027+.0097*k+u()*.005)*R);
       int reps=loop?2:1;
       double g=pow(.001,double(d)/R/decay), y=0;
       vector<float> delay(d);
       for(int i=0;i<n*reps;i++){
          auto &s=a[i%n]; auto &z=delay[i%d];
          y+=.48*(z-y);
          z=(k%2?s.r:s.l)+y*g;
          if(i>=n*(reps-1)) (k%2?s.l:s.r)+=y*wet*.083*(k%3==1?-1:1);
       }
    }
 }
 void save(string path,double level,bool loop=true){
    double energy=0,peak=0;
    for(auto &s:a) energy+=s.l*s.l+s.r*s.r;
    double gain=level/sqrt(energy/(2*n));
    energy=0;
    for(int i=0;i<n;i++){
       double fade=loop?1:ramp(i/60.)*ramp((n-1-i)/500.);
       for(auto p:{&a[i].l,&a[i].r}){
          *p=.82*tanh(*p*gain/.82)*fade;
          energy+=*p**p; peak=max(peak,abs(double(*p)));
       }
    }
    FILE* f=fopen((path+".pcm").c_str(),"wb");
    fwrite(a.data(),sizeof(Frame),n,f);fclose(f);
    printf("%s %.3fs rms %.1f peak %.1f dB\n",path.c_str(),double(n)/R,10*log10(energy/2/n),20*log10(peak));fflush(stdout);
 }
 void bow(double start,double len,int key,double gain,double pan,bool shortBow=false){
    int count=shortBow?2:4;
    for(int j=0;j<count;j++){
       double f=hz(key+.085*nz()),p=u()*T,ph=u()*T,rate=4.5+u()*1.4;
       double att=shortBow?.042:.42+.38*u(),rel=shortBow?.14:.55+.4*u();
       double air=0, drift=u()*T;
       int at=round((start+u()*.038)*R);
       double pos=clamp(pan+.19*nz(),-.94,.94);
       for(int i=0;i<(len+rel)*R;i++){
          double t=double(i)/R;
          double env=ramp(t/att)*ramp((len+rel-t)/rel)*(.85+.13*sin(t*2.6+ph));
          p+=T*f/R*(1+.0022*sin(T*rate*t+ph)+.0014*sin(t*3.3+drift));
          air+=.29*(nz()-air);
          double x=sin(p),c=cos(p),h2=2*x*c,h3=(4*c*c-1)*x,h4=2*c*h3-h2,h5=2*c*h4-h3;
          double v=x+.46*h2+.27*h3+.14*h4+.10*h5+.065*(2*c*h5-h4)+.046*air;
          put(at+i,v*gain*env/sqrt(count),pos);
       }
    }
 }
 void flute(double start,double len,int key,double gain,double slide){
    double p=0,breath=0,air=0,vib=u()*T,rate=4.8+u()*.55;
    for(int i=0;i<(len+.17)*R;i++){
       double t=double(i)/R;
       double env=ramp(t/min(.115,len*.34))*ramp((len+.17-t)/.23);
       double pitch=key+slide*exp(-t*19)+.105*ramp(t/.4)*sin(T*rate*t+vib)-.32*ramp((t-len+.06)/.22);
       p+=T*hz(pitch)/R;
       breath+=.32*(nz()-breath);air+=.09*(breath-air);
       double v=sin(p)+.19*sin(2*p+.25)+.095*sin(3*p)+.024*sin(4*p)+(breath-air)*(.21+.8*exp(-t*17));
       put(round(R*start)+i,gain*env*(.89+.09*sin(5*t+vib))*v,-.09);
    }
 }
 void pluck(double start,int key,double gain,double pan,double sustain=1){
    double f=hz(key),p=0,air=0;
    for(int i=0;i<3.6*R*sustain;i++){
       double t=double(i)/R, d=t/sustain;
       p+=T*f/R*(1+.008*exp(-t*31)+.001*sin(t*16));
       air+=.48*(nz()-air);
       double v=sin(p)+.36*sin(1.0028*p)+.53*sin(2.001*p)*exp(-d*2)+.26*sin(p*3.003)*exp(-d*3)+.17*sin(p*5.014)*exp(-d*7)+air*.25*exp(-d*70);
       put(round(start*R)+i,gain*ramp(t/.005)*exp(-d*2.35)*v,pan);
    }
 }
 void drum(double start,double f,double gain,double pan){
    double air=0;
    for(int i=0;i<R*.85;i++){
       double t=double(i)/R;
       double p=T*f*(t+.012*(1-exp(-t*48)));
       air+=.35*(nz()-air);
       double v=sin(p)*exp(-t*10)+.43*sin(1.51*p)*exp(-t*15)+.28*sin(p*2.28)*exp(-t*19)+air*1.45*exp(-t*61);
       put(round(start*R)+i,v*gain*ramp(t/.002),pan);
    }
 }
};
// Chord voicings from bass to upper divisi. A D pedal returns at each boundary.
const int chords[][5]={{38,50,57,65,76},{34,53,57,62,72},{41,48,57,64,69},
 {36,55,60,64,74},{43,50,58,65,69},{33,52,57,62,67},{40,52,55,62,69},{43,50,59,62,69},
 {38,53,60,69,74},{34,50,57,65,69},{36,48,55,62,65},{33,52,55,61,69}};
struct Note {double beat; int pitch; double duration;};
const vector<vector<Note>> phrases={
 {{.45,69,1.12},{1.8,74,.38},{2.32,76,.63},{3.12,77,1.61},{5.12,74,.7},{6,72,1.12}},
 {{0,69,1.38},{1.57,67,.39},{2.2,64,1.2},{4.5,67,.5},{5.15,69,1.9}},
 {{.8,65,.57},{1.52,69,1.25},{3.05,72,.34},{3.5,74,1.85},{6.1,69,.75}},
 {{.15,71,.74},{1.04,74,.48},{1.7,76,1.45},{4,74,1.3},{5.7,73,.75},{6.7,69,.65}},
 {{0,74,1.85},{2.3,77,.4},{2.84,81,1.57},{4.55,79,.33},{5.06,77,.45},{5.74,74,1.48}},
 {{.4,76,.86},{1.5,79,.73},{2.48,76,.42},{3.12,72,1.64},{5.1,69,.81},{6.32,67,.46}},
 {{1,69,.42},{1.61,74,1.13},{2.95,76,.72},{3.94,77,.94},{5.17,76,.4},{5.78,72,1.45}},
 {{.54,67,.86},{1.66,65,.4},{2.23,64,.6},{3.22,62,2.22}},
 {{.28,74,1.23},{1.82,72,.4},{2.42,69,1.1},{4.18,67,.6},{5.04,69,1.77}}
};
void score(int mode){
 bool title=mode==0, fight=mode==2;
 vector<int> progression=title?vector<int>{0,9,2,3,4,1,5,11,8,1,3,2,4,10,0,5}:
   vector<int>{0,1,2,3,4,9,6,11,8,1,3,2,4,7,10,5,0,9,2,10,4,1,5,11};
 if(fight)progression.insert(progression.end(),{8,3,9,4,6,5,11,5});
 double beat=60./(title?60:(fight?112:64));
 Track a(progression.size()*4*beat);
 vector<int> line=title?vector<int>{-1,0,2,-1,4,5,-1,7}:fight?vector<int>{-1,0,-1,3,4,-1,6,-1,2,5,-1,3,4,6,8,-1}:
   vector<int>{-1,0,2,-1,4,5,-1,8,6,1,-1,7};
 for(int b=0;b<int(progression.size());b++){
    int chord=progression[b]; auto v=chords[chord];
    double time=b*beat*4, swell=.76+.23*sin(T*(b+5.)/progression.size()*2);
    if(b%2==0)a.bow(time-.35,8*beat,38,mode==1?.009:.083,0);
    for(int j=0;j<5;j++){
       double g[]={.22,.145,.135,.092,.046};
       a.bow(time-.37+u()*.18,4*beat+.06,v[j],g[j]*swell*(mode==1 && j==0?.28:1.),(j%2?-.37:.34)*(j?1:.18));
    }
    // Alternating harp/veena answers, leaving air for the reed.
    int arp[][6]={{1,2,4,3,2,1},{2,3,1,4,2,3},{1,3,2,4,3,2},{2,1,3,2,4,1}};
    double positions[]={0,.76,1.52,2.08,2.98,3.52};
    for(int j=0;j<6;j++){
       if((j==3||j==5)&&!fight&&u()<.68)continue;
       if(title&&j%2==1)continue;
       int pitch=v[arp[b%4][j]];
       a.pluck(time+beat*positions[j]+nz()*.018,pitch+(j==4&&b%3==0?12:0),(.095+.06*u())*(j==0?1.3:.8),j%2?.48:-.4,title?1.45:1);
    }
    if(!(b%2)&&line[b/2]>=0){
       int last=69;
       for(auto note:phrases[line[b/2]]){
          double start=time+note.beat*beat+nz()*.016;
          a.flute(start,note.duration*beat,note.pitch,(.21+.06*u())*(title?.81:1),clamp((last-note.pitch)*.23,-1.5,1.2));
          if(note.duration>1.1&&b>=8)a.bow(start,note.duration*beat,note.pitch-12,.068,.35);
          last=note.pitch;
       }
    }
    if(fight){
       for(int j:{0,2,3,5,6}){
          double at=time+j*.5*beat+.009*nz();
          a.bow(at,.30*beat,v[j==3||j==6?1:0]+(j==5?12:0),j==0?.245:.15,-.16,true);
          if(j==0||j==3||(j==6&&b%2))a.drum(at,j?112:73,j?.31:.48,-.16);
       }
       for(int j:{2,4,7})if(j!=7||b%4!=3)a.drum(time+.5*beat*j+.012,185+j*6,.15+.07*u(),.31);
    }else if(!title&&b>=4&&b<20){
       a.drum(time,84,.22,-.17);
       if(b%3)a.drum(time+beat*2.53,171,.085,.26);
    }
 }
 a.room(.64,fight?1.75:3.6);
 a.save(mode==0?"music/main_menu_theme":(fight?"music/combat_theme":"music/forest_exploration"),title?.101:(fight?.127:.119));
}
void nature(){
 Track a(36);
 double low=0,mid=0,side=0;
 for(int i=0;i<a.n;i++){
    double t=double(i)/R,x=nz(); low+=.018*(x-low);mid+=.24*(x-mid);side+=.11*(nz()-side);
    double wind=.55+.18*sin(T*t/9)+.2*sin(T*t/12);
    a.put(i,(low*.63+mid*.047)*wind,-.15);
    a.put(i,side*(.053+.036*cos(T*t/6)),.86);
 }
 for(int j=0;j<118;j++){
    double pan=nz()*.87,t=u()*36,f=3480+u()*380;
    for(int i=0;i<5200;i++){
       double x=double(i)/R;
       a.put(round(t*R)+i,.0022*sin(T*x*f)*pow(sin(x*95),4)*sin(i*T/10400),pan);
    }
 }
 for(int j:{3,14,25,31}){
    double pan=nz()*.8;
    for(int k=0;k<3;k++)
       for(int i=0;i<7200;i++){
          double x=double(i)/R;
          a.put(j*R+10000*k+i,.007*sin(T*x*(1540+130*k+410*x+42*sin(x*21)))*pow(sin(T*i/14400),2),pan);
       }
 }
 a.room(.34,1.3);a.save("ambience/forest_ambience",.045);
}
void effects(){
 vector<string> names={"footsteps","jump","landing","sword_swing_1","sword_swing_2","sword_swing_3","sword_impact","straw","finish","menu_select","menu_confirm","pause","resume","leaves"};
 for(int j=0;j<14;j++){
    double lengths[]={.32,.47,.52,.34,.41,.51,.68,.32,.92,.29,.67,.48,.52,1.4};
    Track a(lengths[j]); double low=0,mid=0,slow=0,motion=0;
    if(j>=9&&j<13){
       a.pluck(.002,j==9?62:(j==10?69:(j==11?57:64)),.5,0,.19);
       if(j!=9)a.pluck(.081,j==10?74:(j==11?50:69),.32,.16,.26);
    }
    if(j==0||j==2||j==7)a.drum(.01,j==2?78:127,.34,0);
    if(j==6||j==8){
       a.drum(.006,j==8?71:104,.7,0);
       for(double f:{423.,833.,1597.,2350.,3691.,4510.}){
          double q=nz(),pan=.42*nz();
          for(int i=0;i<a.n;i++){
             double t=double(i)/R;
             a.put(i,.164*sin(T*f*t*(j==8?.79:1)+q)*exp(-t*(5+f*.003)),pan);
          }
       }
    }
    for(int i=0;i<a.n;i++){
       double t=double(i)/R,x=double(i)/a.n,r=nz(),env=sin(3.14159265*x);
       motion+=.004*(nz()-motion);
       double v=0,peak=.24+.05*(j-3);
       low+=.045*(r-low);mid+=(.14+.27*env)*(r-mid);slow+=.007*(r-slow);
       if(j==1||(j>=3&&j<=5)){
          if(j==1)peak=.38;
          double sw=exp(-pow((x-peak)/.23,2));
          v=(.22*mid+low+slow)*sw*(1+motion*2)+.05*env*mid;
       }else if(j==0||j==2||j==7){
          v=(.4*mid+low)*exp(-t*20)+.17*(mid-low)*exp(-abs(t-.068)*30);
       }else if(j==6||j==8)v=(.65*mid+low)*exp(-t*48);
       else if(j==13)v=(mid-low)*env*env*(.12+abs(motion)*7);
       a.put(i,v,(j>=3&&j<=5)?(x-.5)*(j==4?-1:1):0);
    }
    a.room(.22,.34,false);
    a.save("sfx/"+names[j],j>=9?.057:(j==7?.08:.114),false);
 }
}
// Two related orchestral variations in compound metre.
void guardian(bool corruption){
 const double beat=60./(corruption?136:108);
 Track a(24*6*beat);
 int bass[]={38,34,31,33,38,41,36,33,34,31,38,33};
 int melody[]={74,72,69,65,67,64,69,73,77,76,74,69,72,67,65,64};
 for(int b=0;b<24;b++){
    double start=b*6*beat;
    int k=bass[(b+(b>=12?4:0))%12];
    a.bow(start-.17,6*beat+.22,k,.22,-.1);
    a.bow(start-.13,6*beat+.32,k+19,.105,.48);
    a.bow(start,6*beat,50,.125,-.4);
    for(int j=0;j<12;j++){
      double t=start+j*beat*.5;
      if(j%3==0||j==10||corruption)
        a.bow(t,.43*beat,k+(j%3==0?0:(j%2?12:7)),.19,j%2?.28:-.3,true);
      if(j==0||j==6||j==10||(corruption&&(j==3||j==8||j==11)))
        a.drum(t,j%6?119:61,j%6?.17:.38,j%2?.16:-.16);
      if(j%3==1)a.pluck(t,k+24+(j==4?7:0),.083,.38,.72);
    }
    if(b%4!=3){
      int lead=melody[(b*2)%16]+(b>=16?0:-12);
      a.bow(start,3.4*beat,lead,.18,-.23);
      a.flute(start+beat*3.2,beat*2.43,melody[(b*2+1)%16],.15,-.75);
    }
 }
 a.room(.54,2.6);
 a.save(corruption?"music/corruption":"music/guardian",.123);
}
void calls(){
 string names[]={"alert","lunge","wound","wither","awaken","slam","bark","rupture","release","evade"};
 for(int j=0;j<10;j++){
    double len[]={.72,.49,.37,1.1,2.1,.85,.52,1.6,2.6,.33};
    Track a(len[j]);
    double y=0,p=0;
    for(int i=0;i<a.n;i++){
      double t=double(i)/a.n;
      y+=(nz()-y)*(.05+.33*t);
      p+=T*(j==0?175:(j>=4?49:97))*(1.54-t+.09*sin(38*t))/R;
      double voice=j==1||j==9?0:(sin(p)+.4*sin(2.04*p)+.23*sin(3.7*p))*(1+1.4*y);
      a.put(i,(voice+2*y)*ramp(t*19)*pow(1-t,1.6),.2*sin(7*t));
    }
    if(j>=4&&j<9)a.drum(0,51,.75,0);
    if(j==8)for(int k:{50,57,64,65,74})a.pluck(.045*(k-50),k,.4,.17,1.4);
    a.room(.38,.7,false);
    a.save("sfx/"+names[j],.089,false);
 }
}
int main(int argc,char**){
 if(argc==1){nature();effects();score(1);score(0);score(2);}
 rng.seed(429);
 guardian(false);guardian(true);calls();
 return 0;
}
