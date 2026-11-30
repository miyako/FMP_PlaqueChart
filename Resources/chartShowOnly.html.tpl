<!DOCTYPE html>
<html lang='en'>
<head>
    <meta charset='UTF-8'>
    <meta name='viewport' content='width=device-width, initial-scale=1.0'>
    <title>Document</title>
    <style>
        *{
        margin:0;
        padding:0;
        font:1rem sans-serif;
        }
        .red{
        fill:red
        }
        body{
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items:center;
            flex-direction: column;
        }
        div{
            position:relative;
        }
        .toothNumber {
            margin: 0.125rem auto;
            font-family:sans-serif;
        }
        .tooth{
            cursor:pointer;
        }
        .tooth:active{
            color:red;
        }
        .missing{
            display:none;
        }
    </style>
</head>
<body>

    <main>
        <div class='toothNumber'></div>
        <svg id='svgCanvas'></svg>
        <div class='toothNumber'></div>
    </main>

    <script>
        const h_padding = 50;
const v_padding = 2;
const totalWidth = window.innerWidth - h_padding * 2;
const width = totalWidth / 16;
const json = `__JSON__`;
const divs = document.querySelectorAll('.toothNumber');
divs.forEach((div, index) => {
    div.style.width = totalWidth / 16 + 'rem';
    const nums = [8, 7, 6, 5, 4, 3, 2, 1, 1, 2, 3, 4, 5, 6, 7, 8];
    nums.forEach((num, idx) => {
        let areaCode;
        const tooth = document.createElement('div');
        tooth.textContent = num;
        if (index === 0) {
            if (idx < 8) {
                areaCode = 1;
            } else {
                areaCode = 2
            }
        } else {
            if (idx < 8) {
                areaCode = 4
            } else {
                areaCode = 3
            }
        }
        div.appendChild(tooth);
        tooth.id = 't' + areaCode + num;
        tooth.style.width = width / 16 + 'rem';
        tooth.style.textAlign = 'center';
        div.style.display = 'flex';
        tooth.style.flex = 1;
        tooth.classList.add('tooth');
    })
});

svgCanvas.style.width = totalWidth / 16 + 'rem';

svgCanvas.style.height = width * 2 + v_padding * 2;
const points = getPoints(width, 16, 2); //?
points.forEach(arr => {
    const elm = document.createElementNS('http://www.w3.org/2000/svg', 'path');
    elm.setAttribute('stroke', '#777');
    elm.setAttribute('fill', 'rgba(0,0,0,0)')
    svgCanvas.appendChild(elm);
    elm.setAttribute('d', calcPath(arr));
    elm.classList.add(arr[6]);
    elm.id = arr[6] + arr[7];
    const resultObj = JSON.parse(json);
    const status = resultObj[elm.id];
    if (status) {
        if (status === -1) {
            elm.classList.add('red');
        }
    } else {
        elm.classList.add('missing');
    }
});

function calcPath(arr) {
    return `M${arr[0]} ${arr[1]}L${arr[2]} ${arr[3]}L${arr[4]} ${arr[5]}z`;
}
function getPoints(width, columns, rows, v_padding) {
    let resultArr = [];
    const center_origin = [width / 2, width / 2];
    const left_top = [0, 0];
    const right_top = [width, 0];
    const left_bottom = [0, width];
    const right_bottom = [width, width];
    for (let i = 0; i < columns; i++) {
        for (let j = 0; j < rows; j++) {
            let areaCode;
            if (i < 8) {
                if (j === 0) {
                    areaCode = 1;
                } else {
                    areaCode = 4;
                }
            } else {
                if (j === 0) {
                    areaCode = 2
                } else {
                    areaCode = 3
                }
            }
            const toothCode = 't' + areaCode + (i < 8 ? 8 - i : i % 8 + 1);
            const offsetX = width * i;
            const offsetY = width * j + (v_padding || 0);
            center = [center_origin[0] + offsetX, center_origin[1] + offsetY];
            const leftTop = [left_top[0] + offsetX, left_top[1] + offsetY];
            const rightTop = [right_top[0] + offsetX, right_top[1] + offsetY];
            const rightBottom = [right_bottom[0] + offsetX, right_bottom[1] + offsetY];
            const leftBottom = [left_bottom[0] + offsetX, left_bottom[1] + offsetY];
            const points = [
                [center[0], center[1], leftTop[0], leftTop[1], rightTop[0], rightTop[1], toothCode, j === 0 ? 'b' : 'l'],
                [center[0], center[1], rightTop[0], rightTop[1], rightBottom[0], rightBottom[1], toothCode, i < 8 ? 'm' : 'd'],
                [center[0], center[1], rightBottom[0], rightBottom[1], leftBottom[0], leftBottom[1], toothCode, j === 0 ? 'l' : 'b'],
                [center[0], center[1], leftBottom[0], leftBottom[1], leftTop[0], leftTop[1], toothCode, i < 8 ? 'd' : 'm']
            ];
            resultArr = resultArr.concat(points)
        }
    }
    return resultArr;
}
    </script>
</body>
</html>