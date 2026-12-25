// Original field-inspired sound design. Render in a scratch folder.
#define main legacy_score
#include "render.cpp"
#undef main

void field(string name,double seconds,double pitch,int count,double level,bool loop=false){
 Track a(seconds);
 double low=0,high=0,mid=0,air=0,phase=0;
 for(int i=0;i<a.n;i++){
    double t=double(i)/R, x=t/seconds;
    double z=nz();
    low+=.028*(z-low);mid+=.18*(z-mid);high+=.57*(z-high);
    air+=.004*(z-air);
    double h=x*count-floor(x*count), env=pow(sin(h*T/2),2);
    double v=mid-low;
    if(loop){
       v=(mid-low)*.49+(low-air)*(.8+.13*cos(T*x*3))+.043*(high-mid);
       if(name=="canopy")v=(low-air)*(.8+.36*sin(T*x*2))+.013*(high-mid);
       a.put(i,v,-.48);
       a.put((i+793)%a.n,v,.55);
       continue;
    }
    double f=pitch*(1+.21*sin(h*4.6)+.074*sin(t*41)+.03*low+.12*x);
    phase+=T*f/R;
    if(name=="bird"||name=="distant"){
       v=env*(sin(phase)+.17*sin(2*phase)+.06*high);
    }else if(name=="langur"||name=="bark_call"){
       v=env*((sin(phase)+.4*sin(phase*2.07))*(.3+low)+.43*mid);
    }else if(name=="creak"){
       v=env*(low+.31*sin(phase)*(.29+mid)*(.5+.4*sin(t*84)));
    }else if(name=="hoof"||name=="twig"){
       v=(v+.4*low+.2*sin(phase))*exp(-h*10)*ramp(h*55);
    }else if(name=="snort"){
       v=(v+low)*env*(.58+.3*sin(t*112));
    }else v=(mid-air)*env;
    a.put(i,v,.12*sin(t*3));
 }
 a.room(.35,1.1,loop);
 a.save((loop?"ambience/":"sfx/")+name,level,loop);
}

int main(){
 field("falls",14,0,1,.091,true);field("canopy",18,0,1,.078,true);
 field("hoof",.41,156,2,.046);field("snort",.68,0,1,.053);
 field("bark_call",.53,417,1,.046);field("bird",.86,1750,3,.029);
 field("distant",1.35,1020,2,.026);field("flap",.83,0,5,.052);
 field("langur",1.15,350,3,.048);field("twig",.39,338,3,.053);
 field("creak",1.12,290,2,.034);field("brush",1.9,0,2,.042);
 for(int i=0;i<4;i++){
   Track a(1.9);
   int k[]={74,57,62,69};
   a.pluck(0,k[i],.22,-.2,1.3);
   a.pluck(.105,k[i]+7,.18,.15,1.24);
   if(i>=2)a.pluck(.24,k[i]+12,.14,.21,1.52);
   a.room(.64,2.7,false);
   string labels[]={"windfruit","rootfruit","lamp","gift"};
   a.save("sfx/"+labels[i],.048,false);
 }
}
