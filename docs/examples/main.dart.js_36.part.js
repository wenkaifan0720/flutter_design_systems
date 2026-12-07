((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
aiJ(d){if(d<0)return-1
else if(d===0)return 0
else return 1},
lgo(d,e,f){return(1-f)*d+f*e},
lgn(d,e,f){if(f<d)return d
else if(f>e)return e
return f},
kmx(d,e){var x,w,v,u,t=d[0],s=e[0],r=s[0],q=d[1],p=s[1],o=d[2]
s=s[2]
x=e[1]
w=x[0]
v=x[1]
x=x[2]
u=e[2]
return B.a([t*r+q*p+o*s,t*w+q*v+o*x,t*u[0]+q*u[1]+o*u[2]],y.h)},
kzy(d,e,f){return((d&255)<<16|(e&255)<<8|f&255|4278190080)>>>0},
kzw(d){return A.kzy(A.dPH(d[0]),A.dPH(d[1]),A.dPH(d[2]))},
HG(d){return A.kmx(B.a([A.kj1(d>>>16&255),A.kj1(d>>>8&255),A.kj1(d&255)],y.h),C.auo)},
kj0(d){var x=A.dPH(A.dPI(d))
return A.kzy(x,x,x)},
dPI(d){return 100*A.l9S((d+16)/116)},
kj1(d){var x=d/255
if(x<=0.040449936)return x/12.92*100
else return Math.pow((x+0.055)/1.055,2.4)*100},
dPH(d){var x=d/100
return A.lgn(0,255,C.i.am((x<=0.0031308?x*12.92:1.055*Math.pow(x,0.4166666666666667)-0.055)*255))},
Qr(d){if(d>0.008856451679035631)return Math.pow(d,0.3333333333333333)
else return(903.2962962962963*d+16)/116},
l9S(d){var x=d*d*d
if(x>0.008856451679035631)return x
else return(116*d-16)/903.2962962962963},
Va(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=A.HG(a4),f=g[0],e=g[1],d=g[2],a0=a5.as,a1=a0[0]*(0.401288*f+0.650173*e-0.051461*d),a2=a0[1]*(-0.250268*f+1.204414*e+0.045854*d),a3=a0[2]*(-0.002079*f+0.048952*e+0.953127*d)
a0=a5.at
x=Math.pow(a0*Math.abs(a1)/100,0.42)
w=Math.pow(a0*Math.abs(a2)/100,0.42)
v=Math.pow(a0*Math.abs(a3)/100,0.42)
u=A.aiJ(a1)*400*x/(x+27.13)
t=A.aiJ(a2)*400*w/(w+27.13)
s=A.aiJ(a3)*400*v/(v+27.13)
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
return new A.dFM(o,h,k,B.a([0,0,0],y.h))},
ehi(d){var x=d/100
return(x<=0.0031308?x*12.92:1.055*Math.pow(x,0.4166666666666667)-0.055)*255},
klz(d){var x=Math.pow(Math.abs(d),0.42)
return A.aiJ(d)*400*x/(x+27.13)},
klB(d){var x=A.kmx(d,C.aB2),w=A.klz(x[0]),v=A.klz(x[1]),u=A.klz(x[2])
return Math.atan2((w+v-2*u)/9,(11*w+-12*v+u)/11)},
leQ(d,e){var x,w,v,u,t,s=C.q.ab(e,4)<=1?0:100,r=(e&1)===0?0:100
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
leM(d,e){var x,w,v,u,t,s,r,q,p=B.a([-1,-1,-1],y.h)
for(x=p,w=0,v=0,u=!1,t=!0,s=0;s<12;++s){r=A.leQ(d,s)
if(r[0]<0)continue
q=A.klB(r)
if(!u){v=q
w=v
x=r
p=x
u=!0
continue}if(t||C.i.ab(q-w+25.132741228718345,6.283185307179586)<C.i.ab(v-w+25.132741228718345,6.283185307179586)){if(C.i.ab(e-w+25.132741228718345,6.283185307179586)<C.i.ab(q-w+25.132741228718345,6.283185307179586)){v=q
x=r}else{w=q
p=r}t=!1}}return B.a([p,x],y.d)},
leK(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=A.leM(d,e),h=i[0],g=A.klB(h),f=i[1]
for(x=y.h,w=0;w<3;++w){v=h[w]
u=f[w]
if(v!==u){if(v<u){t=C.i.d8(A.ehi(v)-0.5)
s=C.i.f0(A.ehi(f[w])-0.5)}else{t=C.i.f0(A.ehi(v)-0.5)
s=C.i.d8(A.ehi(f[w])-0.5)}for(r=0;r<8;++r)if(Math.abs(s-t)<=1)break
else{q=C.i.d8((t+s)/2)
p=C.aBZ[q]
v=h[w]
o=(p-v)/(f[w]-v)
v=h[0]
u=f[0]
n=h[1]
m=f[1]
l=h[2]
k=B.a([v+(u-v)*o,n+(m-n)*o,l+(f[2]-l)*o],x)
j=A.klB(k)
if(C.i.ab(e-g+25.132741228718345,6.283185307179586)<C.i.ab(j-g+25.132741228718345,6.283185307179586)){s=q
f=k}else{t=q
g=j
h=k}}}}return B.a([(h[0]+f[0])/2,(h[1]+f[1])/2,(h[2]+f[2])/2],x)},
klD(d){var x=Math.abs(d),w=Math.max(0,27.13*x/(400-x))
return A.aiJ(d)*Math.pow(w,2.380952380952381)},
leO(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=Math.sqrt(a4)*11,f=$.l2W(),e=1/Math.pow(1.64-Math.pow(0.29,f.f),0.73),d=Math.cos(a2+2),a0=Math.sin(a2),a1=Math.cos(a2)
for(x=f.r,w=1/f.y/f.ay,v=f.w,d=23*(0.25*(d+3.8)*3846.153846153846*f.z*f.x),u=y.h,t=a3!==0,s=0;s<5;++s){r=g/100
q=Math.pow((!t||g===0?0:a3/Math.sqrt(r))*e,1.1111111111111112)
p=x*Math.pow(r,w)/v
o=23*(p+0.305)*q/(d+11*q*a1+108*q*a0)
n=o*a1
m=o*a0
l=460*p
k=A.kmx(B.a([A.klD((l+451*n+288*m)/1403),A.klD((l-891*n-261*m)/1403),A.klD((l-220*n-6300*m)/1403)],u),C.atR)
l=k[0]
if(l<0||k[1]<0||k[2]<0)return 0
j=k[1]
i=k[2]
h=0.2126*l+0.7152*j+0.0722*i
if(h<=0)return 0
if(s===4||Math.abs(h-a4)<0.002){if(l>100.01||j>100.01||i>100.01)return 0
return A.kzw(k)}g-=(h-a4)*g/(2*h)}return 0},
jW(d,e,f){var x,w,v,u
if(e<0.0001||f<0.0001||f>99.9999)return A.kj0(f)
x=C.i.ab(d,360)
w=(x<0?x+360:x)/180*3.141592653589793
v=A.dPI(f)
u=A.leO(w,e,v)
if(u!==0)return u
return A.kzw(A.leK(v,w))},
ei(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=new A.c7m()
a4.d=a5
x=$.b1x()
w=A.HG(a5)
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
l=A.aiJ(r)*400*o/(o+27.13)
k=A.aiJ(q)*400*n/(n+27.13)
j=A.aiJ(p)*400*m/(m+27.13)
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
a4.c=116*A.Qr(A.HG(a5)[1]/100)-16
return a4},
f4E:function f4E(d,e,f,g,h,i,j,k,l,m){var _=this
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
dFM:function dFM(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.y=g},
c7m:function c7m(){var _=this
_.d=_.c=_.b=_.a=$}}
B=c[0]
C=c[2]
A=a.updateHolder(c[264],A)
A.f4E.prototype={}
A.dFM.prototype={}
A.c7m.prototype={
i(d,e){var x,w
if(e==null)return!1
if(!(e instanceof A.c7m))return!1
x=e.d
x===$&&B.m()
w=this.d
w===$&&B.m()
return x===w},
ga2(d){var x=this.d
x===$&&B.m()
return C.q.ga2(x)},
I(d){var x,w,v=this.a
v===$&&B.m()
v=C.q.I(C.i.am(v))
x=this.b
x===$&&B.m()
x=C.i.am(x)
w=this.c
w===$&&B.m()
return"H"+v+" C"+x+" T"+C.q.I(C.i.am(w))}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany
x(B.Z,[A.f4E,A.dFM,A.c7m])})()
var y={d:B.I("p<U<q>>"),h:B.I("p<q>")};(function lazyInitializers(){var x=a.lazyFinal
x($,"lYE","l2W",()=>$.b1x())
x($,"lYC","b1x",()=>{var w,v,u,t,s,r,q,p,o,n,m,l,k,j=63.66197723675813*A.dPI(50)/100,i=B.k9p(0.1,50),h=A.lgo(0.59,0.69,0.9999999999999998),g=1-0.2777777777777778*B.kXJ((-j-42)/92)
if(g>1)g=1
else if(g<0)g=0
w=B.a([g*1.0250597119338924+1-g,g*0.9837978481337839+1-g,g*0.9218550445387449+1-g],y.h)
v=5*j
u=1/(v+1)
t=u*u*u*u
s=1-t
r=t*j+0.1*s*s*B.Hd(v,0.3333333333333333)
q=A.dPI(i)/100
v=B.l0t(q)
p=0.725/B.Hd(q,0.2)
o=[B.Hd(r*w[0]*97.555292473/100,0.42),B.Hd(r*w[1]*101.64689848600003/100,0.42),B.Hd(r*w[2]*108.47692442799999/100,0.42)]
n=o[0]
m=o[1]
l=o[2]
k=[400*n/(n+27.13),400*m/(m+27.13),400*l/(l+27.13)]
return new A.f4E(q,(40*k[0]+20*k[1]+k[2])/20*p,p,p,h,1,w,r,B.Hd(r,0.25),1.48+v)})})()};
(a=>{a["sVQSxJ5gss2RshSXGm5BIkmJ9mY="]=a.current})($__dart_deferred_initializers__);