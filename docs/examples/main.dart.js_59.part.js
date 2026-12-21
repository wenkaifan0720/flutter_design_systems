((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
azx(d){if(d<0)return-1
else if(d===0)return 0
else return 1},
oOW(d,e,f){return(1-f)*d+f*e},
oOV(d,e,f){if(f<d)return d
else if(f>e)return e
return f},
nC1(d,e){var x,w,v,u,t=d[0],s=e[0],r=s[0],q=d[1],p=s[1],o=d[2]
s=s[2]
x=e[1]
w=x[0]
v=x[1]
x=x[2]
u=e[2]
return B.a([t*r+q*p+o*s,t*w+q*v+o*x,t*u[0]+q*u[1]+o*u[2]],y.h)},
nTR(d,e,f){return((d&255)<<16|(e&255)<<8|f&255|4278190080)>>>0},
nTP(d){return A.nTR(A.eZ4(d[0]),A.eZ4(d[1]),A.eZ4(d[2]))},
IQ(d){return A.nC1(B.a([A.nwV(d>>>16&255),A.nwV(d>>>8&255),A.nwV(d&255)],y.h),C.aFv)},
nwU(d){var x=A.eZ4(A.eZ5(d))
return A.nTR(x,x,x)},
eZ5(d){return 100*A.oHN((d+16)/116)},
nwV(d){var x=d/255
if(x<=0.040449936)return x/12.92*100
else return Math.pow((x+0.055)/1.055,2.4)*100},
eZ4(d){var x=d/100
return A.oOV(0,255,C.i.a3((x<=0.0031308?x*12.92:1.055*Math.pow(x,0.4166666666666667)-0.055)*255))},
OB(d){if(d>0.008856451679035631)return Math.pow(d,0.3333333333333333)
else return(903.2962962962963*d+16)/116},
oHN(d){var x=d*d*d
if(x>0.008856451679035631)return x
else return(116*d-16)/903.2962962962963},
Sx(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=A.IQ(a4),f=g[0],e=g[1],d=g[2],a0=a5.as,a1=a0[0]*(0.401288*f+0.650173*e-0.051461*d),a2=a0[1]*(-0.250268*f+1.204414*e+0.045854*d),a3=a0[2]*(-0.002079*f+0.048952*e+0.953127*d)
a0=a5.at
x=Math.pow(a0*Math.abs(a1)/100,0.42)
w=Math.pow(a0*Math.abs(a2)/100,0.42)
v=Math.pow(a0*Math.abs(a3)/100,0.42)
u=A.azx(a1)*400*x/(x+27.13)
t=A.azx(a2)*400*w/(w+27.13)
s=A.azx(a3)*400*v/(v+27.13)
r=(11*u+-12*t+s)/11
q=(u+t-2*s)/9
a0=20*t
p=Math.atan2(q,r)*180/3.141592653589793
if(p<0)o=p+360
else o=p>=360?p-360:p
n=o*3.141592653589793/180
m=a5.r
l=a5.y
k=100*Math.pow((40*u+a0+s)/20*a5.w/m,l*a5.ay)
j=k/100
Math.sqrt(j)
i=Math.pow(3846.153846153846*(0.25*(Math.cos((o<20.14?o+360:o)*3.141592653589793/180+2)+3.8))*a5.z*a5.x*Math.sqrt(r*r+q*q)/((20*u+a0+21*s)/20+0.305),0.9)*Math.pow(1.64-Math.pow(0.29,a5.f),0.73)
h=i*Math.sqrt(j)
Math.sqrt(i*l/(m+4))
Math.log(1+0.0228*(h*a5.ax))
Math.cos(n)
Math.sin(n)
return new A.eM3(o,h,k,B.a([0,0,0],y.h))},
fy5(d){var x=d/100
return(x<=0.0031308?x*12.92:1.055*Math.pow(x,0.4166666666666667)-0.055)*255},
nAo(d){var x=Math.pow(Math.abs(d),0.42)
return A.azx(d)*400*x/(x+27.13)},
nAq(d){var x=A.nC1(d,C.aMh),w=A.nAo(x[0]),v=A.nAo(x[1]),u=A.nAo(x[2])
return Math.atan2((w+v-2*u)/9,(11*w+-12*v+u)/11)},
oN1(d,e){var x,w,v,u,t,s=C.q.a5(e,4)<=1?0:100,r=(e&1)===0?0:100
if(e<4){x=(d-s*0.7152-r*0.0722)/0.2126
w=0<=x&&x<=100
v=y.h
if(w)return B.a([x,s,r],v)
else return B.a([-1,-1,-1],v)}else if(e<8){u=(d-r*0.2126-s*0.0722)/0.7152
w=0<=u&&u<=100
v=y.h
if(w)return B.a([r,u,s],v)
else return B.a([-1,-1,-1],v)}else{t=(d-s*0.2126-r*0.7152)/0.0722
w=0<=t&&t<=100
v=y.h
if(w)return B.a([s,r,t],v)
else return B.a([-1,-1,-1],v)}},
oMY(d,e){var x,w,v,u,t,s,r,q,p=B.a([-1,-1,-1],y.h)
for(x=p,w=0,v=0,u=!1,t=!0,s=0;s<12;++s){r=A.oN1(d,s)
if(r[0]<0)continue
q=A.nAq(r)
if(!u){v=q
w=v
x=r
p=x
u=!0
continue}if(t||C.i.a5(q-w+25.132741228718345,6.283185307179586)<C.i.a5(v-w+25.132741228718345,6.283185307179586)){if(C.i.a5(e-w+25.132741228718345,6.283185307179586)<C.i.a5(q-w+25.132741228718345,6.283185307179586)){v=q
x=r}else{w=q
p=r}t=!1}}return B.a([p,x],y.d)},
oMW(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=A.oMY(d,e),h=i[0],g=A.nAq(h),f=i[1]
for(x=y.h,w=0;w<3;++w){v=h[w]
u=f[w]
if(v!==u){if(v<u){t=C.i.cE(A.fy5(v)-0.5)
s=C.i.cd(A.fy5(f[w])-0.5)}else{t=C.i.cd(A.fy5(v)-0.5)
s=C.i.cE(A.fy5(f[w])-0.5)}for(r=0;r<8;++r)if(Math.abs(s-t)<=1)break
else{q=C.i.cE((t+s)/2)
p=C.aNg[q]
v=h[w]
o=(p-v)/(f[w]-v)
v=h[0]
u=f[0]
n=h[1]
m=f[1]
l=h[2]
k=B.a([v+(u-v)*o,n+(m-n)*o,l+(f[2]-l)*o],x)
j=A.nAq(k)
if(C.i.a5(e-g+25.132741228718345,6.283185307179586)<C.i.a5(j-g+25.132741228718345,6.283185307179586)){s=q
f=k}else{t=q
g=j
h=k}}}}return B.a([(h[0]+f[0])/2,(h[1]+f[1])/2,(h[2]+f[2])/2],x)},
nAs(d){var x=Math.abs(d),w=Math.max(0,27.13*x/(400-x))
return A.azx(d)*Math.pow(w,2.380952380952381)},
oN_(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=Math.sqrt(a4)*11,f=$.oA_(),e=1/Math.pow(1.64-Math.pow(0.29,f.f),0.73),d=Math.cos(a2+2),a0=Math.sin(a2),a1=Math.cos(a2)
for(x=f.r,w=1/f.y/f.ay,v=f.w,d=23*(0.25*(d+3.8)*3846.153846153846*f.z*f.x),u=y.h,t=a3!==0,s=0;s<5;++s){r=g/100
q=Math.pow((!t||g===0?0:a3/Math.sqrt(r))*e,1.1111111111111112)
p=x*Math.pow(r,w)/v
o=23*(p+0.305)*q/(d+11*q*a1+108*q*a0)
n=o*a1
m=o*a0
l=460*p
k=A.nC1(B.a([A.nAs((l+451*n+288*m)/1403),A.nAs((l-891*n-261*m)/1403),A.nAs((l-220*n-6300*m)/1403)],u),C.aEW)
l=k[0]
if(l<0||k[1]<0||k[2]<0)return 0
j=k[1]
i=k[2]
h=0.2126*l+0.7152*j+0.0722*i
if(h<=0)return 0
if(s===4||Math.abs(h-a4)<0.002){if(l>100.01||j>100.01||i>100.01)return 0
return A.nTP(k)}g-=(h-a4)*g/(2*h)}return 0},
lt(d,e,f){var x,w,v,u
if(e<0.0001||f<0.0001||f>99.9999)return A.nwU(f)
x=C.i.a5(d,360)
w=(x<0?x+360:x)/180*3.141592653589793
v=A.eZ5(f)
u=A.oN_(w,e,v)
if(u!==0)return u
return A.nTP(A.oMW(v,w))},
eP(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=new A.cO5()
a4.d=a5
x=$.b_U()
w=A.IQ(a5)
v=w[0]
u=w[1]
t=w[2]
s=x.as
r=s[0]*(0.401288*v+0.650173*u-0.051461*t)
q=s[1]*(-0.250268*v+1.204414*u+0.045854*t)
p=s[2]*(-0.002079*v+0.048952*u+0.953127*t)
s=x.at
o=Math.pow(s*Math.abs(r)/100,0.42)
n=Math.pow(s*Math.abs(q)/100,0.42)
m=Math.pow(s*Math.abs(p)/100,0.42)
l=A.azx(r)*400*o/(o+27.13)
k=A.azx(q)*400*n/(n+27.13)
j=A.azx(p)*400*m/(m+27.13)
i=(11*l+-12*k+j)/11
h=(l+k-2*j)/9
s=20*k
g=Math.atan2(h,i)*180/3.141592653589793
if(g<0)f=g+360
else f=g>=360?g-360:g
e=f*3.141592653589793/180
d=x.r
a0=x.y
a1=100*Math.pow((40*l+s+j)/20*x.w/d,a0*x.ay)/100
Math.sqrt(a1)
a2=Math.pow(3846.153846153846*(0.25*(Math.cos((f<20.14?f+360:f)*3.141592653589793/180+2)+3.8))*x.z*x.x*Math.sqrt(i*i+h*h)/((20*l+s+21*j)/20+0.305),0.9)*Math.pow(1.64-Math.pow(0.29,x.f),0.73)
a3=a2*Math.sqrt(a1)
Math.sqrt(a2*a0/(d+4))
Math.log(1+0.0228*(a3*x.ax))
Math.cos(e)
Math.sin(e)
a4.a=f
a4.b=a3
a4.c=116*A.OB(A.IQ(a5)[1]/100)-16
return a4},
hK9:function hK9(d,e,f,g,h,i,j,k,l,m){var _=this
_.f=d
_.r=e
_.w=f
_.x=g
_.y=h
_.z=i
_.as=j
_.at=k
_.ax=l
_.ay=m},
eM3:function eM3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.y=g},
cO5:function cO5(){var _=this
_.d=_.c=_.b=_.a=$}}
B=c[0]
C=c[2]
A=a.updateHolder(c[262],A)
A.hK9.prototype={}
A.eM3.prototype={}
A.cO5.prototype={
j(d,e){var x,w
if(e==null)return!1
if(!(e instanceof A.cO5))return!1
x=e.d
x===$&&B.q()
w=this.d
w===$&&B.q()
return x===w},
ga7(d){var x=this.d
x===$&&B.q()
return C.q.ga7(x)},
N(d){var x,w,v=this.a
v===$&&B.q()
v=C.q.N(C.i.a3(v))
x=this.b
x===$&&B.q()
x=C.i.a3(x)
w=this.c
w===$&&B.q()
return"H"+v+" C"+x+" T"+C.q.N(C.i.a3(w))}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany
x(B.a8,[A.hK9,A.eM3,A.cO5])})()
var y={d:B.L("o<U<t>>"),h:B.L("o<t>")};(function lazyInitializers(){var x=a.lazyFinal
x($,"pEz","oA_",()=>$.b_U())
x($,"pEx","b_U",()=>{var w,v,u,t,s,r,q,p,o,n,m,l,k,j=63.66197723675813*A.eZ5(50)/100,i=B.nls(0.1,50),h=A.oOW(0.59,0.69,0.9999999999999998),g=1-0.2777777777777778*B.eB7((-j-42)/92)
if(g>1)g=1
else if(g<0)g=0
w=B.a([g*1.0250597119338924+1-g,g*0.9837978481337839+1-g,g*0.9218550445387449+1-g],y.h)
v=5*j
u=1/(v+1)
t=u*u*u*u
s=1-t
r=t*j+0.1*s*s*B.KX(v,0.3333333333333333)
q=A.eZ5(i)/100
v=B.oxK(q)
p=0.725/B.KX(q,0.2)
o=[B.KX(r*w[0]*97.555292473/100,0.42),B.KX(r*w[1]*101.64689848600003/100,0.42),B.KX(r*w[2]*108.47692442799999/100,0.42)]
n=o[0]
m=o[1]
l=o[2]
k=[400*n/(n+27.13),400*m/(m+27.13),400*l/(l+27.13)]
return new A.hK9(q,(40*k[0]+20*k[1]+k[2])/20*p,p,p,h,1,w,r,B.KX(r,0.25),1.48+v)})})()};
(a=>{a["sD/55ax6cqsmzgeFm3kWyv3+2KU="]=a.current})($__dart_deferred_initializers__);