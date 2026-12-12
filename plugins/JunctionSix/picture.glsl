uniform vec2 resolution;
uniform float time, amplitude, energy;
uniform float param1,param2,param3,param4,param5,param6,param7,param8;
uniform float param9,param10,param11,param12,param13,param14,param15,param16;
in vec2 uv;
out vec4 color;

const int GROOVE_TEXT=0;
const int KIT_TEXT=8;
const int LANE_TEXT=12;
const int STYLE_TEXT=18;
const int STROKES=16;
const int ZERO=26;
const int SLASH=36;
const ivec4 stroke_data[152]=ivec4[152](
    ivec4(26,2640,1333,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(6,636,3645,4544),
    ivec4(4433,3303,3342,4241),
    ivec4(4130,3000,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(4536,3616,1605,501),
    ivec4(110,1030,3041,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(6,626,2645,4541),
    ivec4(4120,2000,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(4606,600,40,333),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(4606,600,333,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(4536,3616,1605,501),
    ivec4(110,1030,3041,4143),
    ivec4(4323,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(600,4640,343,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(646,2620,40,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(1646,4641,4130,3010),
    ivec4(1001,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(600,4603,340,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(600,40,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(6,623,2346,4640),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(6,640,4046,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(105,516,1636,3645),
    ivec4(4541,4130,3010,1001),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(6,636,3645,4544),
    ivec4(4433,3303,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(105,516,1636,3645),
    ivec4(4541,4130,3010,1001),
    ivec4(2240,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(6,636,3645,4544),
    ivec4(4433,3303,2340,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(4536,3616,1605,504),
    ivec4(413,1333,3342,4241),
    ivec4(4130,3010,1001,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(646,2620,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(601,110,1030,3041),
    ivec4(4146,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(620,2046,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(610,1023,2330,3046),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(640,4600,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(623,2346,2320,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(646,4600,40,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(105,516,1636,3645),
    ivec4(4541,4130,3010,1001),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(1426,2620,1030,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(516,1636,3645,4544),
    ivec4(4400,40,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(636,3645,4544,4433),
    ivec4(3313,3342,4241,4130),
    ivec4(3000,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(3603,343,3630,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(4606,603,333,3342),
    ivec4(4241,4130,3010,1001),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(4536,3616,1605,501),
    ivec4(110,1030,3041,4142),
    ivec4(4233,3313,1302,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(646,4610,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(405,516,1636,3645),
    ivec4(4544,4433,3313,1304),
    ivec4(1302,201,110,1030),
    ivec4(3041,4142,4233,-1),
    ivec4(110,1030,3041,4145),
    ivec4(4536,3616,1605,504),
    ivec4(413,1333,3344,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(46,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1),
    ivec4(-1,-1,-1,-1)
);
const ivec4 word_data[46]=ivec4[46](
    ivec4(15,14,2,10),
    ivec4(4,19,37,37),
    ivec4(18,10,8,15),
    ivec4(37,37,37,37),
    ivec4(14,13,4,3),
    ivec4(17,14,15,37),
    ivec4(14,17,1,8),
    ivec4(19,37,37,37),
    ivec4(18,19,14,12),
    ivec4(15,37,37,37),
    ivec4(17,4,11,0),
    ivec4(24,37,37,37),
    ivec4(3,20,18,10),
    ivec4(37,37,37,37),
    ivec4(1,11,0,13),
    ivec4(10,37,37,37),
    ivec4(21,4,11,21),
    ivec4(4,19,37,37),
    ivec4(21,14,11,19),
    ivec4(0,6,4,37),
    ivec4(2,7,17,14),
    ivec4(12,4,37,37),
    ivec4(3,20,18,19),
    ivec4(37,37,37,37),
    ivec4(10,8,2,10),
    ivec4(37,37,37,37),
    ivec4(18,13,0,17),
    ivec4(4,37,37,37),
    ivec4(2,11,14,18),
    ivec4(4,3,37,37),
    ivec4(14,15,4,13),
    ivec4(37,37,37,37),
    ivec4(17,8,12,37),
    ivec4(37,37,37,37),
    ivec4(12,4,19,0),
    ivec4(11,37,37,37),
    ivec4(14,5,5,37),
    ivec4(37,37,37,37),
    ivec4(18,14,5,19),
    ivec4(37,37,37,37),
    ivec4(7,0,17,3),
    ivec4(37,37,37,37),
    ivec4(18,7,14,17),
    ivec4(19,37,37,37),
    ivec4(11,14,13,6),
    ivec4(37,37,37,37)
);
float aa;

float lineInk(float distance, float thickness) {
    return 1.0-smoothstep(thickness-aa*.6,thickness+aa*.6,distance);
}

float trace(vec2 p, vec2 a, vec2 b) {
    vec2 edge=b-a;
    float part=clamp(dot(p-a,edge)/dot(edge,edge),0.,1.);
    return length(p-a-edge*part);
}

float letter(vec2 p, int n, float size) {
    if (p.x < -1. || p.x > 4.*size+1. || p.y < -1. || p.y > 6.*size+1.) return 0.;
    float distance=999.;
    for (int i=0; i<STROKES; i++) {
        int s=stroke_data[n*(STROKES/4)+i/4][i%4];
        if (s<0) break;
        vec2 a=vec2(s/1000,(s/100)%10)*size;
        vec2 b=vec2((s/10)%10,s%10)*size;
        distance=min(distance,trace(p,a,b));
    }
    return lineInk(distance,max(.68,.39*size));
}

float word(vec2 p,int key,float size) {
    int ch=int(floor((p.x+size*.5)/(6.*size)));
    if (ch<0 || ch>=8 || p.y < -1. || p.y > 6.*size+1.) return 0.;
    return letter(p-vec2(float(ch)*6.*size,0.),word_data[key*2+ch/4][ch%4],size);
}

float figure(vec2 p,int n,float s) {
    if (n<10) return letter(p-vec2(6.*s,0.),ZERO+n,s);
    return max(letter(p,ZERO+n/10,s),letter(p-vec2(6.*s,0.),ZERO+n%10,s));
}

int setting(float f,int high) {
    return clamp(int(floor(f+.5)),0,high);
}

int spanFor(int key, int row) {
    if (key < 16) return 16-key;
    if (key < 31) return row%2==1 ? 31-key : 16;
    return row%2==0 ? 46-key : 16;
}
void main() {
    vec2 p=uv*vec2(960.,315.);
    aa=315./max(1.,resolution.y);
    int hits[6]=int[6](setting(param1,16),setting(param2,16),setting(param3,16),
        setting(param4,16),setting(param5,16),setting(param6,16));
    int rotation[6]=int[6](setting(param9,15),setting(param10,15),setting(param11,15),
        setting(param12,15),setting(param13,15),setting(param14,15));
    int pairs[3]=int[3](setting(param7,45),setting(param8,45),setting(param15,45));
    float a=sqrt(clamp(amplitude,0.,1.));
    float e=sqrt(clamp(energy*2.5,0.,1.));
    float c=.014;
    // A single complete Euclidean cycle per row, with the wrap point marked.
    int row=clamp(int(floor((274.-p.y)/43.)),0,5);
    float y=251.-43.*float(row);
    float yo=p.y-y;
    int n=spanFor(pairs[row/2],row);
    int count=min(hits[row],n);
    int turn=rotation[row]%n;
    float x0=150.;
    float gap=42.;
    int cell=int(floor((p.x-x0)/gap));
    float x=p.x-x0-(float(cell)+.5)*gap;
    if(cell>=0 && cell<16) {
        float bar=lineInk(abs(x+.5*gap),.54);
        if(p.y>13. && p.y<277.)
            c=max(c,bar*(cell%4==0?.27:.074));
        if(cell%4==0) c=max(c,figure(p-vec2(x0+gap*float(cell)+2.,286.),cell/4+1,1.65)*.8);
        if(abs(yo)<19. && cell<n) {
            c=max(c,.43*lineInk(abs(yo),.54)*lineInk(abs(x),2.8));
            int phase=(cell+n-turn)%n;
            if((phase*count)%n<count) {
                float v=phase==0 ? 1. : phase%4==0 ? .81 : .65;
                float h=(8.+6.*e+1.6*a)*v;
                float w=row==2 ? 5.4 : row==4 ? 7. : 12.5;
                float fade=exp(-max(0.,x+w)*(.035+.012*float(row)));
                float edge=(abs(x)<w ? 1. : 0.);
                float wave=cos((x+w)*(.32+.085*float(row)));
                float line=lineInk(abs(yo),h*fade*(.78+.22*wave));
                c=max(c,edge*line*v*(.86+.14*a));
                if(phase==0) c=max(c,lineInk(abs(yo-15.5),.85)*lineInk(abs(x),w)*.91);
            }
        }
        if(cell==n-1 && abs(yo)<16.) c=max(c,lineInk(abs(x-gap*.5+1.6),.76)*.67);
    }
    c=max(c,word(p-vec2(20.,y-5.5),LANE_TEXT+row,1.95)*(count==0?.39:.86));
    c=max(c,figure(p-vec2(843.,y-4.8),count,1.8)*.94);
    c=max(c,letter(p-vec2(865.,y-4.8),SLASH,1.8)*.45);
    c=max(c,figure(p-vec2(876.,y-4.8),n,1.8)*.74);
    c=max(c,figure(p-vec2(915.,y-4.8),turn,1.8)*.87);
    // Rotation arrow and clock lamp.
    c=max(c,lineInk(abs(p.y-291.),.78)*lineInk(abs(p.x-925.),9.)*.8);
    c=max(c,lineInk(abs(abs(p.y-291.)+p.x-935.),.86)*lineInk(abs(p.x-932.),3.)*.8);
    c=max(c,lineInk(length(p-vec2(26.,291.)),4.3)*(.28+.66*clamp(param16*.01,0.,1.)));
    for(int i=0;i<14;i++){
        float value=.31+.69*step(float(i)/14.,e);
        c=max(c,value*lineInk(abs(p.x-43.-6.*float(i)),1.24)*lineInk(abs(p.y-291.),3.2));
    }
    color=vec4(vec3(c),1.);
}
