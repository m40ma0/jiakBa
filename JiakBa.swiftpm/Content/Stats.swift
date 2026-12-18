import Foundation

struct SourceClaim: Identifiable, Sendable {
    let id: String
    let text: String
    let source: String
    let url: String?
}

enum Stats {
    static let claims: [SourceClaim] = [
        .init(id: "age", text: "Citizens aged 65 and above made up 21.4% of Singapore's citizen population in 2026.", source: "National Population and Talent Division, Longevity (30 Sep 2026)", url: "https://www.population.gov.sg/our-population/population-trends/longevity/"),
        .init(id: "dialect", text: "Chinese dialects as the most frequently spoken home language declined from 23.8% in 2000 to 8.7% in 2020 among residents aged 5 and above.", source: "IPS Working Paper 74 (May 2026), citing Department of Statistics", url: "https://lkyspp.nus.edu.sg/docs/default-source/ips/ips-working-papers-no-74.pdf"),
        .init(id: "helpers", text: "Singapore had 323,800 migrant domestic workers in June 2026.", source: "Ministry of Manpower, Foreign Workforce Numbers", url: "https://www.mom.gov.sg/foreign-workforce-numbers"),
        .init(id: "dementiaStudy", text: "The WiSE 2023 study estimated that 8.8% (about 1 in 11) of Singapore residents aged 60 and above had dementia.", source: "Institute of Mental Health / National Healthcare Group, WiSE 2023 (28 Aug 2024)", url: "https://www.nhghealth.com.sg/media/public/content/Media_Release_WISE_2_28Aug2024_IMH_Final.pdf"),
        .init(id: "careNeeds", text: "In WiSE 2023, 62.3% of people with dementia needed care most of the time; 37% of their caregivers reported care burden.", source: "Institute of Mental Health / National Healthcare Group, WiSE 2023 (28 Aug 2024)", url: "https://www.nhghealth.com.sg/media/public/content/Media_Release_WISE_2_28Aug2024_IMH_Final.pdf"),
        .init(id: "careHealthHub", text: "Communication guidance: use simple steps, avoid arguing, and consider calm redirection.", source: "HealthHub, My elderly parent: managing dementia", url: "https://www.healthhub.sg/programmes/mindsg/caring-for-others/my-elderly-parent-managing-dementia"),
        .init(id: "careDementiaSG", text: "Communication guidance: acknowledge how a person feels and redirect gently when useful.", source: "Dementia Singapore, Redirecting the dementia brain", url: "https://dementia.org.sg/blog/2018/08/17/redirecting-the-dementia-brain/")
    ]
}
