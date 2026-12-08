((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,F,A={
l_U(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dD([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
lFC(d,e,f){var x
A:{if(D.bF===d||D.mE===d){x=e-f
break A}if(D.qe===d){x=e-0.5857864376269049*f
break A}if(D.a5Q===d||D.a5R===d){x=e
break A}if(D.a5S===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
ky3(d,e){var x,w=B.lV(d,e,0.3333333333333333)
w.toString
x=B.lV(d,e,0.6666666666666666)
x.toString
return new B.dD([d,w,x,e])},
kYm(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.dD([v,new B.r(s+t*m,u+w*m),new B.r(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
kxu(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.kYm(new A.jCj(),new A.jCk(),2)
case 5:return A.kYm(new A.jCl(),new A.jCm(),2)
case 1:return D.ds3
case 2:return B.a([A.ky3(C.jV,C.dk)],y.e)
case 3:return B.a([A.ky3(C.jV,G.wy),A.ky3(G.wy,C.dk)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.d9(x)))
v=new A.jCn()
u=B.a([C.jV],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.r(v.$2(1-(t-1)/x,e),r))
u.push(new B.r(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.lV(s,p,0.3333333333333333)
o.toString
n=B.lV(s,p,0.6666666666666666)
n.toString
x.push(new B.dD([s,o,n,p]))}return x}},
lLk(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aP(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.r((i+t)/2,(h+s)/2)
C.e.lp(f,w)
C.e.XV(f,w,B.a([new B.dD([p,new B.r(r,l),new B.r(i,h),g]),new B.dD([g,new B.r(t,s),new B.r(k,j),m])],x))}return f},
l0b(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ek(8,D.e4O,!1,y.S)
for(x=y.e,w=J.cy(d),v=0;v<6;++v){u=D.OZ[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.lLk(A.kxu(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.dD([new B.r(o.a+m.a*t,o.b+m.b*t),new B.r(l.a+k.a*t,l.b+k.b*t),new B.r(j.a+i.a*t,j.b+i.b*t),new B.r(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
jFJ(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.OZ[x]===d?1:0)
return w},
ky2(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cy(d),w=J.cy(e),v=0;v<x.gah(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
a0J(d){var x,w,v
for(x=J.cy(d),w=0,v=1;v<x.gah(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.OZ[w]},
dy7(d){var x,w,v,u=A.a0J(d).a
for(x=J.cy(d),w=0;w<x.gah(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
ph(d,e,f,g,h){var x=null
return new A.kg(h,x,d,f,e?D.aOv:D.zq,x,x,x,0,g)},
J4(d){var x,w,v,u=null
A:{if(d instanceof A.kg){x=d
break A}if(d instanceof B.bZ){w=d.a
v=d.b
x=A.ph(v,!1,u,w,D.bF)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.ph(v,!1,u,w,D.mE)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.ph(v,!1,u,w,D.qe)
break A}if(d instanceof B.jt){w=d.a
x=A.ph(C.bh,!0,u,w,D.bF)
break A}x=u
break A}return x},
kPS(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.ky2(d.ga6e(),e.ga6e(),f)
if(d.gaky()||e.gaky()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.ky2(d.apS(v),e.apS(v),f))
u=C.e.cN(w,new A.eHT())
t=B.ey(d.a,e.a,f)
s=A.a0J(x)
r=A.a0J(w[0])
q=A.a0J(w[1])
p=A.a0J(w[2])
o=A.a0J(w[3])
n=B.nM(d.d,e.d,f)
n.toString
m=A.l_U(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.b7(l,e.e,f)
else l=f<0.5?l:e.e
k=A.dy7(x)
if(u)w=null
j=B.mL(d.x,e.x,f)
i=B.b7(d.y,e.y,f)
i.toString
return new A.kg(s,new A.chQ(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.ey(d.a,e.a,f)
t=A.a0J(x)
s=B.nM(d.d,e.d,f)
s.toString
r=A.l_U(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.b7(q,e.e,f)
else q=f<0.5?q:e.e
p=A.dy7(x)
o=B.mL(d.x,e.x,f)
n=B.b7(d.y,e.y,f)
n.toString
return new A.kg(t,null,s,q,r,p,null,o,n,w)},
lqu(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bL(d[x],e[x]))return!1
return!0},
Gk:function Gk(d,e){this.a=d
this.b=e},
jCj:function jCj(){},
jCk:function jCk(){},
jCl:function jCl(){},
jCm:function jCm(){},
jCn:function jCn(){},
chQ:function chQ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eI1:function eI1(){},
kg:function kg(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
eHY:function eHY(){},
eHT:function eHT(){},
eHX:function eHX(){},
eHU:function eHU(d,e){this.a=d
this.b=e},
eHW:function eHW(d,e,f){this.a=d
this.b=e
this.c=f},
eHV:function eHV(d,e){this.a=d
this.b=e},
eHS:function eHS(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eHZ:function eHZ(){},
jq:function jq(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
eI_:function eI_(d){this.a=d},
eI0:function eI0(){},
d3u:function d3u(){},
d3v:function d3v(){}},D,G,E
J=c[1]
B=c[0]
C=c[2]
H=c[326]
F=c[338]
A=a.updateHolder(c[301],A)
D=c[633]
G=c[809]
E=c[332]
A.Gk.prototype={
a8(){return"RawCornerStyle."+this.b}}
A.chQ.prototype={
gamP(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb1(d){return C.e.cN(this.gamP(),new A.eI1())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.chQ&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga3(d){var x=this
return B.aF(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kH(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.B("topStart",t.a),new B.B("topEnd",t.b),new B.B("bottomStart",t.c),new B.B("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.e.aW(s,", ")+")"},
I(d){return this.kH()}}
A.kg.prototype={
gxK(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
ga6e(){var x=this.r
return x==null?A.jFJ(this.b):x},
gaky(){if(this.w==null){var x=this.c
x=x==null?null:x.gb1(0)
x=x===!1}else x=!0
return x},
apS(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gamP()[d]
if(w!=null)return A.jFJ(w)
return this.ga6e()},
ga4d(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.bF){w=x.c
w=w==null?null:C.e.cN(w.gamP(),new A.eHY())
w=w!==!1}return w},
auD(d,e){var x=this,w=x.x
return new A.kg(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.E:w).D(0,d),Math.max(x.y,e),x.a)},
pj(d){return this.auD(d,0)},
geA(){var x=this.a.gh6()
return new B.L(x,x,x,x)},
ac(d){var x,w=this,v=w.a.ac(d),u=w.d.bn(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bn(0,d)
return new A.kg(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
a7C(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.zq
return new A.kg(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
aT(d){var x=null
return this.a7C(x,x,x,d,x)},
ii(d){var x=null
return this.a7C(d,x,x,x,x)},
arR(d,e){return this.a7C(d,e,null,null,null)},
iN(d,e){var x=A.J4(d)
if(x!=null)return A.kPS(x,this,e)
return this.q_(d,e)},
iQ(d,e){var x=A.J4(d)
if(x!=null)return A.kPS(this,x,e)
return this.q0(d,e)},
aTt(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.Y(a4),a1=d.x,a2=a1==null?null:a1.Y(a4)
if(a2==null)a2=C.E
x=a3.aV(-a5)
w=new A.eHX()
v=new A.eHV(new A.eHU(d,w),new A.eHW(d,Math.max(x.gbv()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.H
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaky()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.apS(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ek(4,d.ga6e(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].pA(0,C.ai)
o=g[1].pA(0,C.ai)
f=g[2].pA(0,C.ai)
e=B.pg(x,g[3].pA(0,C.ai),f,a1,o).DW()
return new B.bA(x,B.a([new B.az(e.e,e.f),new B.az(e.r,e.w),new B.az(e.x,e.y),new B.az(e.z,e.Q)],y.K),m)},
Ug(d,e,f){var x=this.aTt(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.pg(x.a,w[3],t,v,u)},
bXQ(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.r(e,d),new B.r(a0,d),new B.r(a0,a1),new B.r(e,a1)],y.g)
a1=$.H()
e=B.a([],y.v)
x=new B.al(a1.r,C.R,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.eHS(a2,v,s,r)
p=q.$1(C.jV)
u=p.a
t=p.b
if(v===0){u=new B.bJ(u,t)
e.push(u)
t=x.f
if(t!=null)u.bH(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.av(u,t)
e.push(u)
t=x.f
if(t!=null)u.bH(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.kxu(a1,s,r):A.l0b(w,s,r)
else{n=a5[v]
o=A.dy7(n)==null?A.kxu(A.a0J(n),s,r):A.l0b(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.J)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.qL(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bH(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.P(new B.dJ())
return x},
xf(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga4d()){x=new B.al($.H().r,C.R,null,null,B.a([],y.v))
x.P(new B.fg(p.Ug(d,e,f)))
return x}x=$.l9Y()
B.mM(p)
w=x.a.get(p)
if(w==null){w=B.ar(y.z,y.i)
x.Z(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bA(new B.y(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gah(w)>=8)w.bS(0)
q=p.aTt(new B.F(0,0,0+v,0+t),e,f)
r=p.bXQ(q.a,q.b,q.c)
w.Z(0,s,r)}return r.cm(new B.r(x,u))},
c8(d,e){return this.xf(d,e,0)},
hm(d){return this.c8(d,null)},
fi(d,e){return this.xf(d,e,this.a.gh6())},
l3(d){return this.fi(d,null)},
gnd(){return!0},
l0(d,e,f,g){if(this.ga4d())d.cJ(this.Ug(e,g,0),f)
else d.ai(this.xf(e,g,0),f)},
rP(d,e,f){return this.l0(d,e,f,null)},
f0(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aM)return
x=t.b
if(x===0){if(u.ga4d())d.cJ(u.Ug(e,f,0),t.jP())
else d.ai(u.xf(e,f,0),t.jP())
return}if(u.ga4d()){x=u.Ug(e,f,-t.gt3())
w=u.Ug(e,f,t.gh6())
$.H()
v=B.I()
v.r=t.a.gt()
d.vl(x,w,v)
return}d.ai(u.xf(e,f,-(x*t.d)/2),t.jP())},
T(d,e){return this.f0(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.kg&&e.a.i(0,x.a)&&e.b===x.b&&J.z(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bL(e.r,x.r)&&A.lqu(e.w,x.w)&&J.z(e.x,x.x)&&e.y===x.y},
ga3(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cC(v)
x=w.w
if(x==null)x=null
else x=B.cC(new B.nR(x,new A.eHZ(),B.aJ(x).k("nR<1,a0?>")))
return B.aF(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gxK())x="full"
else{w=u.d
x=t.length===0?w.I(0):w.I(0)+", full at "+C.e.aW(t,", ")}t=u.c
v=t==null||t.gb1(0)?"":" "+t.kH()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.I(0)+")"}}
A.jq.prototype={
hv(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
b_f(d,e){var x,w,v,u=this,t=null,s=d===E.b1
if(s||d===E.aN)x=C.bh
else{x=u.hv(d)
x=B.eS(new B.az(x,x))}w=s?D.aOv:D.zq
v=s?u.r:t
return new A.kg(u.a,t,x,v,w,u.w,t,t,0,e)},
Cy(d){return this.b_f(d,C.o)},
aqE(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.aN
x=d.b
if(x==null)x=E.aN
w=d.c
if(w==null)w=E.aN
v=d.d
if(v==null)v=E.aN
if(i===x&&x===w&&w===v)return k.b_f(i,e)
u=new A.eI_(k)
t=new A.eI0()
s=C.e.l(B.a([i,x,w,v],y.U),E.b1)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.kg(k.a,j,new H.hS(r,q,p,u),l,new B.dD([o,n,m,t]),k.w,j,j,0,e)},
nz(d){return this.aqE(d,C.o)},
pr(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.jq(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
FN(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.jq(v,u,t,s,r,q,x.r,w)},
b0g(d){var x=null
return this.FN(x,d,x,x,x,x)},
b0q(d){var x=null
return this.FN(x,x,x,x,d,x)},
b0m(d){var x=null
return this.FN(x,x,x,d,x,x)},
b0k(d){var x=null
return this.FN(x,x,d,x,x,x)},
b0f(d){var x=null
return this.FN(d,x,x,x,x,x)},
b0s(d){var x=null
return this.FN(x,x,x,x,x,d)},
a7F(d,e,f,g,h){return this.FN(d,e,f,g,h,null)},
WA(d,e,f,g){return this.FN(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.jq&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bL(e.w,w.w)
else x=!0
return x},
ga3(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cC(w)
return B.aF(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.d3u.prototype={}
A.d3v.prototype={}
var z=a.updateTypes(["A(Gk?)","az(jK)","q(jK)"])
A.jCj.prototype={
$1(d){return new B.r(1-Math.sin(d),1-Math.cos(d))},
$S:225}
A.jCk.prototype={
$1(d){return new B.r(-Math.cos(d),Math.sin(d))},
$S:225}
A.jCl.prototype={
$1(d){return new B.r(Math.cos(d),Math.sin(d))},
$S:225}
A.jCm.prototype={
$1(d){return new B.r(-Math.sin(d),Math.cos(d))},
$S:225}
A.jCn.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cC(e*d)/e},
$S:11}
A.eI1.prototype={
$1(d){return d==null},
$S:z+0}
A.eHY.prototype={
$1(d){return d==null||d===D.bF},
$S:z+0}
A.eHT.prototype={
$1(d){return A.dy7(d)==null},
$S:1444}
A.eHX.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cy(d),w=0,v=0;v<6;++v){u=D.OZ[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.lFC(u,e,f)}return w},
$S:561}
A.eHU.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:561}
A.eHW.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eL(this.c.$3(d,x,e)),0))},
$S:1446}
A.eHV.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.az(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.L(g,0,1)
if(g===0)return w
x=this.b
x=B.ams(w,new B.az(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1447}
A.eHS.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aM(0,D.dxF[w].bn(0,d.a*x.c)).aM(0,D.dn9[w].bn(0,d.b*x.d))},
$S:267}
A.eHZ.prototype={
$1(d){return d},
$S:555}
A.eI_.prototype={
$1(d){var x
if(d===E.aN||d===E.b1)x=C.ai
else{x=this.a.hv(d)
x=new B.az(x,x)}return x},
$S:z+1}
A.eI0.prototype={
$1(d){return d===E.b1?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Gk,B.f8)
v(B.cS,[A.jCj,A.jCk,A.jCl,A.jCm,A.eI1,A.eHY,A.eHT,A.eHX,A.eHU,A.eHV,A.eHS,A.eHZ,A.eI_,A.eI0])
v(B.dG,[A.jCn,A.eHW])
v(B.a0,[A.d3v,A.d3u])
w(A.chQ,A.d3v)
w(A.kg,B.ct)
w(A.jq,A.d3u)
x(A.d3u,B.bl)
x(A.d3v,B.bl)})()
B.ck(b.typeUniverse,JSON.parse('{"kg":{"ct":[],"e8":[]}}'))
var y=(function rtii(){var x=B.K
return{_:x("nA"),b:x("p<U<q>>"),g:x("p<r>"),v:x("p<e5>"),K:x("p<az>"),U:x("p<jK>"),e:x("p<+(r,r,r,r)>"),s:x("p<n>"),n:x("p<q>"),m:x("p<Gk?>"),H:x("U<q>"),i:x("jb"),z:x("+(y,l8?,q)"),S:x("+(r,r,r,r)"),Q:x("pk")}})();(function constants(){var x=a.makeConstList
D.qe=new A.Gk(2,"bevel")
D.bF=new A.Gk(0,"round")
D.zq=new B.dD([0,0,0,0])
D.dn9=x([C.jV,C.dk,F.Ho,F.mB],y.g)
D.mE=new A.Gk(1,"continuous")
D.a5Q=new A.Gk(3,"notch")
D.a5R=new A.Gk(4,"step")
D.a5S=new A.Gk(5,"concave")
D.OZ=x([D.bF,D.mE,D.qe,D.a5Q,D.a5R,D.a5S],B.K("p<Gk>"))
D.dPY=new B.r(0.72,0)
D.dQm=new B.r(0.44,0)
D.aIK=new B.r(0.22,0.22)
D.e4I=new B.dD([C.jV,D.dPY,D.dQm,D.aIK])
D.dP8=new B.r(0,0.44)
D.dPr=new B.r(0,0.72)
D.e4J=new B.dD([D.aIK,D.dP8,D.dPr,C.dk])
D.ds3=x([D.e4I,D.e4J],y.e)
D.dxF=x([C.dk,F.Ho,F.mB,C.jV],y.g)
D.qd=new A.jq(D.bF,4,8,12,16,28,null,null)
D.aOv=new B.dD([1,1,1,1])
D.e4O=new B.dD([C.M,C.M,C.M,C.M])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"m5U","l9Y",()=>B.qc("RawCornerBorder paths"))})()};
(a=>{a["SSs3xsiNmaFr/KeOblfppobSQOo="]=a.current})($__dart_deferred_initializers__);