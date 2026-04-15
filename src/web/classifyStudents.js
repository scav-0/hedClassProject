/**
 * Method for returning classification result for students
 * @param {} modules students results in modules, must contain amount of credits and year of module too
 * @param {*} rules programme rules
 * @returns classification result alongside a reason for the grade
 */
export function classifyStudent(modules, rules) {

    let y1_failed = false;
    let y1_credits = 0;

    let y2_total = 0;
    let y2_credits = 0;

    let y3_total = 0;
    let y3_credits = 0;

    let failedDissertation = false;
    let failCount = 0;
    let canBeCompensated = true;
    let compensated = false;

    for (let m of modules) {
        let mark = m.mark;
        //assume compensation doesnt apply to first year
        if(m.year===1){
            if(mark<rules.pass_mark){
                y1_failed=true;
            }
            y1_credits+=m.credits;
        }else{
        //If result is a resit and result is capped, apply cap rules
        if (m.is_resit && rules.resit_capped) {
            mark = Math.min(mark, rules.resit_capped_at);
        }

        //if failed module, count the number of fails
        if (mark < rules.pass_mark) {
            failCount++;
            if (mark < rules.compensation_min_mark) {
                canBeCompensated = false;
            }
        }
        //if module is disseration, apply dissertation rules
        if (m.name.toLowerCase() === 'dissertation') {
            if (mark < rules.dissertation_min_mark) {
                failedDissertation = true;
            }
        }
        //now multiply mark by credits in the module
        const weighted = mark * m.credits;

        if (m.year === 2) {
            y2_total += weighted;
            y2_credits += m.credits;
        } else if (m.year === 3) {
            y3_total += weighted;
            y3_credits += m.credits;
        }
    }
    }

    let y2_avg = 0;
    let y3_avg = 0;
    if (y2_credits != 0 && y3_credits != 0) {
        y2_avg = y2_total / y2_credits;
        y3_avg = y3_total / y3_credits;
    }

    const final_avg = (y2_avg * (rules.y2_weight / 100)) + (y3_avg * (rules.y3_weight / 100));

    if(y1_credits<120||y2_credits<120||y3_credits<120){
        return {
            y2_avg,
            y3_avg,
            final_avg,
            classification: 'Fail',
            reason: 'Not enough credits'
        };
    }

    if(y1_failed){
        return {
            y2_avg,
            y3_avg,
            final_avg,
            classification: 'Fail',
            reason: 'Failed year one'
        };
    }

    if (failedDissertation) {
        return {
            y2_avg,
            y3_avg,
            final_avg,
            classification: 'Fail',
            reason: 'Failed dissertation module'
        };
    }

    if (failCount > 0) {
        //compensation not allowed - > fail
        if (!rules.compensation_allowed) {
            return {
                y2_avg,
                y3_avg,
                final_avg,
                classification: 'Fail',
                reason: `${failCount} failed module(s)`
            };
        } else {
            if (!canBeCompensated) {
                return {
                    y2_avg,
                    y3_avg,
                    final_avg,
                    classification: 'Fail',
                    reason: `Failed module below compensation threshold.`
                };
            } else {
                if (failCount <= rules.max_failed_modules) {
                    compensated = true;
                } else {
                    return {
                        y2_avg,
                        y3_avg,
                        final_avg,
                        classification: 'Fail',
                        reason: `${failCount} failed module(s)`
                    };
                }
            }
        }

    }


    let classification = '';
    
    if (final_avg >= Number(rules.first_boundary)) {
        classification = 'First Class Honours';
    } else if (final_avg >= Number(rules.upper_second_boundary)) {
        classification = 'Upper Second Class';
    } else if (final_avg >= Number(rules.lower_second_boundary)) {
        classification = 'Lower Second Class';
    } else if (final_avg >= Number(rules.third_boundary)) {
        classification = 'Third Class Honours';
    } else {
        classification = 'Fail';
    }
   
    if (final_avg === 0) {
        return {
            y2_avg,
            y3_avg,
            final_avg,
            classification,
            reason: 'Error 0 average',
        };
    }

    return {
        y2_avg,
        y3_avg,
        final_avg,
        classification,
        reason: compensated ? 'Compensated' : 'Auto-Calculated',
    };
}

